import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/court.dart';
import '../repositories/court_repository.dart';
import '../services/favorites_service.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../utils/court_filters.dart';
import '../widgets/sportmap_brand.dart';

const sports = [
  'Todos',
  'Baloncesto',
  'Fútbol',
  'Voleibol',
  'Tenis',
  'Fútbol de salón',
  'Multideportivo',
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  String query = '', sport = 'Todos';
  Widget offlineFavorites(
    String uid,
  ) => FutureBuilder<List<Map<String, Object?>>>(
    future: FavoritesService().list(uid),
    builder: (context, snapshot) {
      if (snapshot.hasError)
        return Center(
          child: Text('No se pudieron abrir los favoritos: ${snapshot.error}'),
        );
      if (!snapshot.hasData)
        return const Center(child: CircularProgressIndicator());
      if (snapshot.data!.isEmpty)
        return const Center(child: Text('Aún no tienes favoritos'));
      return ListView(
        children: snapshot.data!
            .map(
              (item) => ListTile(
                title: Text('${item['name']}'),
                subtitle: Text('${item['sport']} · ${item['address']}'),
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text('${item['name']}'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${item['sport']} · ${item['address']}'),
                        const SizedBox(height: 12),
                        Text('${item['description']}'),
                        const SizedBox(height: 12),
                        Text(
                          'Ubicación: ${item['latitude']}, ${item['longitude']}',
                        ),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cerrar'),
                      ),
                    ],
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.favorite),
                  onPressed: () async {
                    await FavoritesService().remove(uid, '${item['courtId']}');
                    if (mounted) setState(() {});
                  },
                ),
              ),
            )
            .toList(),
      );
    },
  );
  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthViewModel>().user!.uid;
    return Scaffold(
      appBar: AppBar(
        title: const SportMapBrand(compact: true),
        actions: [
          if (tab == 0)
            IconButton(
              onPressed: () => context.push('/new'),
              icon: const Icon(Icons.add_circle_outline),
            ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOutCubic,
        child: tab == 2
            ? KeyedSubtree(
                key: const ValueKey('favorites'),
                child: offlineFavorites(uid),
              )
            : StreamBuilder<List<Court>>(
                key: ValueKey('tab-$tab'),
                stream: CourtRepository().watch(),
                builder: (context, snapshot) {
                  if (snapshot.hasError)
                    return Center(
                      child: Text(
                        'No se pudieron cargar las canchas: ${snapshot.error}',
                      ),
                    );
                  if (!snapshot.hasData)
                    return const Center(child: CircularProgressIndicator());
                  final courts = snapshot.data!;
                  if (tab == 1)
                    return FlutterMap(
                      key: ValueKey(
                        courts.isEmpty ? 'empty-map' : courts.first.id,
                      ),
                      options: MapOptions(
                        initialCenter: courts.isEmpty
                            ? const LatLng(-17.3935, -66.1570)
                            : LatLng(
                                courts.first.latitude,
                                courts.first.longitude,
                              ),
                        initialZoom: 12,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.sportmap.sportmap',
                        ),
                        MarkerLayer(
                          markers: courts
                              .map(
                                (c) => Marker(
                                  point: LatLng(c.latitude, c.longitude),
                                  width: 50,
                                  height: 50,
                                  child: IconButton(
                                    onPressed: () =>
                                        context.push('/court', extra: c),
                                    icon: const Icon(
                                      Icons.location_pin,
                                      color: Color(0xFFB9F567),
                                      size: 38,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const Align(
                          alignment: Alignment.bottomRight,
                          child: ColoredBox(
                            color: Color(0xCC121714),
                            child: Padding(
                              padding: EdgeInsets.all(4),
                              child: Text(
                                '© OpenStreetMap contributors',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  if (tab == 3)
                    return ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        const CircleAvatar(
                          radius: 38,
                          child: Icon(Icons.person, size: 40),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            context.read<AuthViewModel>().user?.displayName ??
                                'Deportista',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        Center(
                          child: Text(
                            context.read<AuthViewModel>().user?.email ?? '',
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text('Mis canchas'),
                        ...courts
                            .where((c) => c.ownerId == uid)
                            .map(
                              (c) => ListTile(
                                title: Text(c.name),
                                onTap: () => context.push('/court', extra: c),
                              ),
                            ),
                        const SizedBox(height: 24),
                        OutlinedButton.icon(
                          onPressed: () =>
                              context.read<AuthViewModel>().logout(),
                          icon: const Icon(Icons.logout),
                          label: const Text('Cerrar sesión'),
                        ),
                      ],
                    );
                  final filtered = filterCourts(courts, query, sport);
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(22),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF344B28),
                                    Color(0xFF202A23),
                                  ],
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'EXPLORA · SPORTMAP',
                                    style: TextStyle(
                                      color: Color(0xFFB9F567),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 2,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Encuentra tu próxima cancha',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${courts.length} ${courts.length == 1 ? 'espacio disponible' : 'espacios disponibles'}',
                                    style: const TextStyle(
                                      color: Color(0xFFBFCBBF),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),
                            TextField(
                              decoration: const InputDecoration(
                                prefixIcon: Icon(Icons.search),
                                hintText: 'Buscar por nombre',
                              ),
                              onChanged: (v) => setState(() => query = v),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 42,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: sports
                                    .map(
                                      (s) => Padding(
                                        padding: const EdgeInsets.only(
                                          right: 8,
                                        ),
                                        child: ChoiceChip(
                                          label: Text(s),
                                          selected: sport == s,
                                          onSelected: (_) =>
                                              setState(() => sport = s),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: filtered.isEmpty
                            ? const Center(
                                child: Text('No se encontraron canchas'),
                              )
                            : ListView.builder(
                                itemCount: filtered.length,
                                itemBuilder: (_, i) {
                                  final c = filtered[i];
                                  return Card(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: () =>
                                          context.push('/court', extra: c),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (c.imageUrl.isNotEmpty)
                                            Stack(
                                              children: [
                                                Hero(
                                                  tag: 'court-${c.id}',
                                                  child: Image.network(
                                                    c.imageUrl,
                                                    height: 190,
                                                    width: double.infinity,
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (_, _, _) =>
                                                        const SizedBox(
                                                          height: 90,
                                                          child: Center(
                                                            child: Icon(
                                                              Icons
                                                                  .broken_image,
                                                            ),
                                                          ),
                                                        ),
                                                  ),
                                                ),
                                                Positioned(
                                                  top: 12,
                                                  right: 12,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                          vertical: 7,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                        0xE6121714,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            30,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      c.isPublic
                                                          ? 'PÚBLICA'
                                                          : 'PRIVADA',
                                                      style: const TextStyle(
                                                        color: Color(
                                                          0xFFB9F567,
                                                        ),
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        letterSpacing: 1,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          Padding(
                                            padding: const EdgeInsets.all(16),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  c.name,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleLarge
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  '${c.sport} · ${c.isPublic ? 'Pública' : 'Privada'}',
                                                ),
                                                const SizedBox(height: 6),
                                                Row(
                                                  children: [
                                                    const Icon(
                                                      Icons
                                                          .location_on_outlined,
                                                      size: 16,
                                                      color: Color(0xFFB9F567),
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Expanded(
                                                      child: Text(
                                                        c.address,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 10),
                                                Text(
                                                  c.price == 0
                                                      ? 'Gratis'
                                                      : 'Bs ${c.price.toStringAsFixed(2)} / hora',
                                                  style: const TextStyle(
                                                    color: Color(0xFFB9F567),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
      ),
      floatingActionButton: tab == 0
          ? FloatingActionButton(
              onPressed: () => context.push('/new'),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Inicio',
          ),
          NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Mapa'),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            label: 'Favoritos',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
