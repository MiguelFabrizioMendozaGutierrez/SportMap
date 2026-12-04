import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/court.dart';
import '../repositories/court_repository.dart';
import '../services/cloudinary_service.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../utils/form_validators.dart';
import 'home_page.dart';

class CourtFormPage extends StatefulWidget {
  const CourtFormPage({super.key, this.court});
  final Court? court;
  @override
  State<CourtFormPage> createState() => _CourtFormPageState();
}

class _CourtFormPageState extends State<CourtFormPage> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.court?.name);
  late final description = TextEditingController(
    text: widget.court?.description,
  );
  late final address = TextEditingController(text: widget.court?.address);
  late final hours = TextEditingController(text: widget.court?.hours);
  late final price = TextEditingController(
    text: widget.court?.price.toString() ?? '0',
  );
  late final latitude = TextEditingController(
    text: widget.court?.latitude.toString() ?? '',
  );
  late final longitude = TextEditingController(
    text: widget.court?.longitude.toString() ?? '',
  );
  final mapController = MapController();
  late String sport = widget.court?.sport ?? sports[1];
  late Set<String> selectedSports = widget.court == null
      ? {sports[1]}
      : widget.court!.availableSports.toSet();
  late bool isPublic = widget.court?.isPublic ?? true;
  late bool locationSelected = widget.court != null;
  late LatLng location = LatLng(
    widget.court?.latitude ?? -17.3935,
    widget.court?.longitude ?? -66.1570,
  );
  XFile? photo;
  bool saving = false;
  String? error;

  Future<void> selectPhoto(ImageSource source) async {
    final selected = await ImagePicker().pickImage(source: source);
    if (selected == null) return;
    try {
      final size = await selected.length();
      validateCourtImage(selected.name, selected.mimeType, size);
      if (mounted)
        setState(() {
          photo = selected;
          error = null;
        });
    } on FormatException catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (_) {
      if (mounted) setState(() => error = 'No se pudo abrir la fotografía');
    }
  }

  void updateLocationFromFields() {
    final lat = double.tryParse(latitude.text.trim());
    final lon = double.tryParse(longitude.text.trim());
    if (FormValidators.coordinate(latitude.text, latitude: true) != null ||
        FormValidators.coordinate(longitude.text, latitude: false) != null)
      return;
    final point = LatLng(lat!, lon!);
    setState(() {
      location = point;
      locationSelected = true;
    });
    mapController.move(point, mapController.camera.zoom);
  }

  @override
  void dispose() {
    name.dispose();
    description.dispose();
    address.dispose();
    hours.dispose();
    price.dispose();
    latitude.dispose();
    longitude.dispose();
    mapController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    if (!locationSelected) {
      setState(() => error = 'Selecciona la ubicación de la cancha');
      return;
    }
    if (sport == 'Multideportivo' && selectedSports.isEmpty) {
      setState(() => error = 'Selecciona al menos un deporte');
      return;
    }
    final selectedLatitude = double.parse(latitude.text.trim());
    final selectedLongitude = double.parse(longitude.text.trim());
    if (photo == null && (widget.court?.imageUrl.isEmpty ?? true)) {
      setState(() => error = 'Selecciona una fotografía');
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final uid = context.read<AuthViewModel>().user!.uid;
      if (widget.court != null && widget.court!.ownerId != uid)
        throw Exception('No puedes editar esta cancha');
      final url = photo == null
          ? widget.court?.imageUrl ?? ''
          : await CloudinaryService().upload(photo!);
      await CourtRepository().save(
        Court(
          id: widget.court?.id ?? '',
          name: name.text.trim(),
          sport: sport,
          sports: sport == 'Multideportivo' ? selectedSports.toList() : [sport],
          description: description.text.trim(),
          address: address.text.trim(),
          isPublic: isPublic,
          hours: hours.text.trim(),
          price: double.parse(price.text.trim()),
          imageUrl: url,
          latitude: selectedLatitude,
          longitude: selectedLongitude,
          ownerId: uid,
        ),
      );
      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.court == null ? 'Registrar cancha' : 'Editar cancha'),
    ),
    body: Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Nombre'),
            validator: (v) =>
                FormValidators.requiredText(v, 'el nombre', 2, 120),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: sport,
            decoration: const InputDecoration(labelText: 'Deporte'),
            items: sports
                .skip(1)
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (s) => setState(() {
              sport = s!;
              if (s != 'Multideportivo') selectedSports = {s};
            }),
          ),
          if (sport == 'Multideportivo') ...[
            const SizedBox(height: 12),
            const Text('Deportes disponibles'),
            Wrap(
              spacing: 8,
              children: sports
                  .skip(1)
                  .where((s) => s != 'Multideportivo')
                  .map(
                    (s) => FilterChip(
                      label: Text(s),
                      selected: selectedSports.contains(s),
                      onSelected: (selected) => setState(() {
                        if (selected) {
                          selectedSports.add(s);
                        } else {
                          selectedSports.remove(s);
                        }
                      }),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 12),
          TextFormField(
            controller: description,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Descripción'),
            validator: (v) =>
                FormValidators.requiredText(v, 'la descripción', 10, 2000),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: address,
            decoration: const InputDecoration(labelText: 'Dirección'),
            validator: (v) =>
                FormValidators.requiredText(v, 'la dirección', 5, 300),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Cancha pública'),
            value: isPublic,
            onChanged: (v) => setState(() => isPublic = v),
          ),
          TextFormField(
            controller: hours,
            decoration: const InputDecoration(labelText: 'Horario'),
            validator: (v) =>
                FormValidators.requiredText(v, 'el horario', 1, 150),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: price,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Precio por hora (Bs)',
            ),
            validator: FormValidators.price,
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => selectPhoto(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Galería'),
              ),
              OutlinedButton.icon(
                onPressed: () => selectPhoto(ImageSource.camera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Tomar foto'),
              ),
            ],
          ),
          if (photo != null) ...[
            Text(photo!.name),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(photo!.path),
                height: 160,
                fit: BoxFit.cover,
              ),
            ),
          ],
          const Text(
            'JPG, PNG o WebP · máximo 5 MB. Usa una foto de la cancha que tengas permiso para compartir.',
          ),
          const SizedBox(height: 16),
          const Text('Toca el mapa para seleccionar la ubicación'),
          SizedBox(
            height: 260,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: location,
                initialZoom: 13,
                onTap: (_, point) => setState(() {
                  location = point;
                  locationSelected = true;
                  latitude.text = point.latitude.toStringAsFixed(7);
                  longitude.text = point.longitude.toStringAsFixed(7);
                }),
              ),
              mapController: mapController,
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.sportmap.sportmap',
                ),
                MarkerLayer(
                  markers: locationSelected
                      ? [
                          Marker(
                            point: location,
                            child: const Icon(
                              Icons.location_pin,
                              color: Color(0xFFB9F567),
                              size: 40,
                            ),
                          ),
                        ]
                      : [],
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
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: latitude,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Latitud'),
                  validator: (value) =>
                      FormValidators.coordinate(value, latitude: true),
                  onChanged: (_) => updateLocationFromFields(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: longitude,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Longitud'),
                  validator: (value) =>
                      FormValidators.coordinate(value, latitude: false),
                  onChanged: (_) => updateLocationFromFields(),
                ),
              ),
            ],
          ),
          if (error != null)
            Text(error!, style: const TextStyle(color: Colors.redAccent)),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: saving ? null : save,
            child: saving
                ? const CircularProgressIndicator()
                : const Text('Guardar cancha'),
          ),
        ],
      ),
    ),
  );
}
