import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../models/court.dart';
import '../repositories/court_repository.dart';
import '../viewmodels/auth_viewmodel.dart';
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
  late String sport = widget.court?.sport ?? sports[1];
  late bool isPublic = widget.court?.isPublic ?? true;
  late LatLng location = LatLng(
    widget.court?.latitude ?? -17.3935,
    widget.court?.longitude ?? -66.1570,
  );
  XFile? photo;
  bool saving = false;
  String? error;
  @override
  void dispose() {
    name.dispose();
    description.dispose();
    address.dispose();
    hours.dispose();
    price.dispose();
    super.dispose();
  }

  Future<String> upload(XFile image) async {
    const cloud = String.fromEnvironment('CLOUDINARY_CLOUD_NAME');
    const preset = String.fromEnvironment('CLOUDINARY_UPLOAD_PRESET');
    if (cloud.isEmpty || preset.isEmpty)
      throw Exception('Configura Cloudinary con --dart-define');
    final bytes = await image.readAsBytes();
    if (bytes.length > 5 * 1024 * 1024)
      throw Exception('La imagen supera 5 MB');
    final fileName = image.name.toLowerCase();
    final supportedExtension = ['.jpg', '.jpeg', '.png', '.webp'].any(fileName.endsWith);
    if (!supportedExtension || (image.mimeType != null && !['image/jpeg', 'image/png', 'image/webp'].contains(image.mimeType)))
      throw Exception('Usa JPG, PNG o WebP');
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('https://api.cloudinary.com/v1_1/$cloud/image/upload'),
    );
    request.fields['upload_preset'] = preset;
    request.files.add(
      http.MultipartFile.fromBytes('file', bytes, filename: image.name),
    );
    final response = await http.Response.fromStream(await request.send());
    if (response.statusCode != 200)
      throw Exception('No se pudo subir la imagen: ${response.body}');
    return jsonDecode(response.body)['secure_url'] as String;
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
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
          : await upload(photo!);
      await CourtRepository().save(
        Court(
          id: widget.court?.id ?? '',
          name: name.text.trim(),
          sport: sport,
          description: description.text.trim(),
          address: address.text.trim(),
          isPublic: isPublic,
          hours: hours.text.trim(),
          price: double.parse(price.text),
          imageUrl: url,
          latitude: location.latitude,
          longitude: location.longitude,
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
            validator: required,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: sport,
            decoration: const InputDecoration(labelText: 'Deporte'),
            items: sports
                .skip(1)
                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                .toList(),
            onChanged: (s) => setState(() => sport = s!),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: description,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Descripción'),
            validator: required,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: address,
            decoration: const InputDecoration(labelText: 'Dirección'),
            validator: required,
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
            validator: required,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: price,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Precio por hora (Bs)',
            ),
            validator: (v) => (double.tryParse(v ?? '') ?? -1) < 0
                ? 'Ingresa un precio válido'
                : null,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () async {
              final selected = await ImagePicker().pickImage(
                source: ImageSource.gallery,
              );
              if (selected != null) setState(() => photo = selected);
            },
            icon: const Icon(Icons.photo_library_outlined),
            label: Text(photo?.name ?? 'Seleccionar fotografía'),
          ),
          const SizedBox(height: 16),
          const Text('Toca el mapa para seleccionar la ubicación'),
          SizedBox(
            height: 260,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: location,
                initialZoom: 13,
                onTap: (_, point) => setState(() => location = point),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.sportmap.sportmap',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: location,
                      child: const Icon(
                        Icons.location_pin,
                        color: Color(0xFFB9F567),
                        size: 40,
                      ),
                    ),
                  ],
                ),
                const Align(
                  alignment: Alignment.bottomRight,
                  child: ColoredBox(
                    color: Color(0xCC121714),
                    child: Padding(
                      padding: EdgeInsets.all(4),
                      child: Text('© OpenStreetMap contributors', style: TextStyle(fontSize: 11)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${location.latitude.toStringAsFixed(5)}, ${location.longitude.toStringAsFixed(5)}',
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
  String? required(String? value) =>
      (value ?? '').trim().isEmpty ? 'Campo obligatorio' : null;
}
