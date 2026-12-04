import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/court.dart';
import '../repositories/court_repository.dart';
import '../services/favorites_service.dart';
import '../viewmodels/auth_viewmodel.dart';

class CourtDetailPage extends StatelessWidget {
  const CourtDetailPage({super.key, required this.court});
  final Court court;

  Future<void> openDirections(BuildContext context) async {
    final destination = '${court.latitude},${court.longitude}';
    final url = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': destination,
      'dir_action': 'navigate',
    });
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        throw Exception('No se encontró una aplicación de mapas');
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudo abrir la ruta. Revisa tu conexión y la aplicación de mapas.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.read<AuthViewModel>().user!.uid;
    return Scaffold(
      appBar: AppBar(
        title: Text(court.name),
        actions: [
          if (court.ownerId == uid) ...[
            IconButton(
              onPressed: () => context.push('/edit', extra: court),
              icon: const Icon(Icons.edit),
            ),
            IconButton(
              onPressed: () async {
                final yes = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('¿Eliminar cancha?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancelar'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Eliminar'),
                      ),
                    ],
                  ),
                );
                if (yes == true && context.mounted) {
                  await CourtRepository().delete(court.id);
                  if (context.mounted) context.pop();
                }
              },
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (court.imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.network(
                court.imageUrl,
                height: 250,
                fit: BoxFit.cover,
              ),
            ),
          const SizedBox(height: 20),
          Text(court.name, style: Theme.of(context).textTheme.headlineMedium),
          Text('${court.sport} · ${court.isPublic ? 'Pública' : 'Privada'}'),
          const SizedBox(height: 20),
          Text(court.description),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(court.address),
            subtitle: Text('${court.latitude}, ${court.longitude}'),
          ),
          FilledButton.icon(
            onPressed: () => openDirections(context),
            icon: const Icon(Icons.directions),
            label: const Text('Cómo llegar'),
          ),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(court.hours),
          ),
          ListTile(
            leading: const Icon(Icons.payments_outlined),
            title: Text(
              court.price == 0
                  ? 'Gratis'
                  : 'Bs ${court.price.toStringAsFixed(2)} / hora',
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () async {
              await FavoritesService().add(uid, court);
              if (context.mounted)
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Guardada en favoritos')),
                );
            },
            icon: const Icon(Icons.favorite_border),
            label: const Text('Guardar favorito'),
          ),
        ],
      ),
    );
  }
}
