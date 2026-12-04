import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class CourtRoute {
  const CourtRoute(this.points, this.distanceMeters, this.durationSeconds);
  final List<LatLng> points;
  final double distanceMeters;
  final double durationSeconds;
}

class RoutingService {
  Future<CourtRoute> route(
    LatLng origin,
    LatLng destination,
    String mode,
  ) async {
    final response = await http
        .post(
          Uri.https('valhalla1.openstreetmap.de', '/route'),
          headers: {
            'Content-Type': 'application/json',
            'X-Client-Id': 'sportmap-univalle',
          },
          body: jsonEncode({
            'locations': [
              {'lat': origin.latitude, 'lon': origin.longitude},
              {'lat': destination.latitude, 'lon': destination.longitude},
            ],
            'costing': mode,
            'format': 'osrm',
            'shape_format': 'geojson',
            'language': 'es-ES',
          }),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('No se pudo calcular una ruta por calles');
    }
    final routes =
        (jsonDecode(response.body) as Map<String, dynamic>)['routes']
            as List<dynamic>?;
    if (routes == null || routes.isEmpty) {
      throw Exception('No se encontró una ruta para estos puntos');
    }
    final route = routes.first as Map<String, dynamic>;
    final coordinates =
        (route['geometry'] as Map<String, dynamic>)['coordinates']
            as List<dynamic>;
    final points = coordinates.map((value) {
      final pair = value as List<dynamic>;
      return LatLng((pair[1] as num).toDouble(), (pair[0] as num).toDouble());
    }).toList();
    if (points.isEmpty) throw Exception('La ruta no contiene puntos');
    return CourtRoute(
      points,
      (route['distance'] as num).toDouble(),
      (route['duration'] as num).toDouble(),
    );
  }
}
