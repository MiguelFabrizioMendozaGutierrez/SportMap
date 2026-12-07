import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/court.dart';
import '../repositories/court_repository.dart';
import '../services/favorites_service.dart';
import '../viewmodels/auth_viewmodel.dart';

class CourtDetailPage extends StatelessWidget {
  const CourtDetailPage({super.key, required this.court});
  final Court court;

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
              child: Hero(
                tag: 'court-${court.id}',
                child: Image.network(
                  court.imageUrl,
                  height: 250,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          const SizedBox(height: 24),
          Text(
            court.name,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text(court.sport)),
              Chip(label: Text(court.isPublic ? 'Pública' : 'Privada')),
              Chip(
                label: Text(
                  court.price == 0
                      ? 'Gratis'
                      : 'Bs ${court.price.toStringAsFixed(2)} / hora',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(court.description),
          const SizedBox(height: 18),
          Text(
            'UBICACIÓN Y HORARIO',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: const Color(0xFFB9F567), letterSpacing: 1.4),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(court.address),
            subtitle: Text('${court.latitude}, ${court.longitude}'),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => context.push('/route', extra: court),
            icon: const Icon(Icons.directions),
            label: const Text('Cómo llegar'),
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: Text(court.hours),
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
