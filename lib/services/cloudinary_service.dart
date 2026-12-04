import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

void validateCourtImage(String name, String? mimeType, int byteLength) {
  if (byteLength <= 0) throw const FormatException('La imagen está vacía');
  if (byteLength > 5 * 1024 * 1024)
    throw const FormatException('La imagen supera 5 MB');
  final lowerName = name.toLowerCase();
  final supported = ['.jpg', '.jpeg', '.png', '.webp'].any(lowerName.endsWith);
  if (!supported ||
      (mimeType != null &&
          !['image/jpeg', 'image/png', 'image/webp'].contains(mimeType))) {
    throw const FormatException('Usa JPG, PNG o WebP');
  }
}

class CloudinaryService {
  Future<String> upload(XFile image) async {
    const cloud = String.fromEnvironment('CLOUDINARY_CLOUD_NAME');
    const preset = String.fromEnvironment('CLOUDINARY_UPLOAD_PRESET');
    if (cloud.isEmpty || preset.isEmpty)
      throw StateError('Configura Cloudinary con --dart-define');
    final bytes = await image.readAsBytes();
    validateCourtImage(image.name, image.mimeType, bytes.length);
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
      throw StateError('No se pudo subir la imagen: ${response.statusCode}');
    final result = jsonDecode(response.body) as Map<String, dynamic>;
    final url = result['secure_url'];
    if (url is! String || !url.startsWith('https://'))
      throw const FormatException('Cloudinary no devolvió una URL segura');
    return url;
  }
}
