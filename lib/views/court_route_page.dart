import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/court.dart';
import '../services/routing_service.dart';

class CourtRoutePage extends StatefulWidget {
  const CourtRoutePage({super.key, required this.court});
  final Court court;

  @override
  State<CourtRoutePage> createState() => _CourtRoutePageState();
}

class _CourtRoutePageState extends State<CourtRoutePage> {
  final controller = MapController();
  LatLng? origin;
  CourtRoute? route;
  bool loading = false;
  String? error;
  String mode = 'pedestrian';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => useCurrentLocation());
  }

  LatLng get destination =>
      LatLng(widget.court.latitude, widget.court.longitude);

  Future<void> useCurrentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      if (!mounted) return;
      setState(
        () => error = 'Activa la ubicación del dispositivo o toca un punto de inicio en el mapa.',
      );
      return;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (!mounted) return;
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(
        () => error =
            'Permite la ubicación o toca un punto de inicio en el mapa.',
      );
      return;
    }
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      await calculate(LatLng(position.latitude, position.longitude));
    } catch (_) {
      if (mounted)
        setState(
          () => error =
              'No se obtuvo tu ubicación. Toca un punto de inicio en el mapa.',
        );
    }
  }

  Future<void> calculate(LatLng start) async {
    setState(() {
      origin = start;
      route = null;
      error = null;
      loading = true;
    });
    try {
      final result = await RoutingService().route(start, destination, mode);
      if (!mounted) return;
      setState(() => route = result);
      controller.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints([
            start,
            destination,
            ...result.points,
          ]),
          padding: const EdgeInsets.fromLTRB(40, 40, 40, 80),
        ),
      );
    } catch (_) {
      if (mounted)
        setState(
          () => error = 'No se pudo calcular la ruta. Comprueba la conexión o elige otro inicio.',
        );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Ruta a ${widget.court.name}')),
    body: Stack(
      children: [
        FlutterMap(
          mapController: controller,
          options: MapOptions(
            initialCenter: destination,
            initialZoom: 15,
            onTap: (_, point) => calculate(point),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.sportmap.sportmap',
            ),
            if (route != null)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: route!.points,
                    color: const Color(0xFFB9F567),
                    strokeWidth: 6,
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
                Marker(
                  point: destination,
                  width: 52,
                  height: 52,
                  child: const Icon(
                    Icons.location_pin,
                    color: Color(0xFFB9F567),
                    size: 46,
                  ),
                ),
                if (origin != null)
                  Marker(
                    point: origin!,
                    width: 48,
                    height: 48,
                    child: const Icon(
                      Icons.my_location,
                      color: Colors.blueAccent,
                      size: 36,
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
                  child: Text(
                    '© OpenStreetMap contributors · Ruta: Valhalla',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ),
          ],
        ),
        Positioned(
          left: 12,
          right: 12,
          top: 12,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.court.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(widget.court.address),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ChoiceChip(
                        label: const Text('A pie'),
                        selected: mode == 'pedestrian',
                        onSelected: (_) {
                          setState(() => mode = 'pedestrian');
                          if (origin != null) calculate(origin!);
                        },
                      ),
                      ChoiceChip(
                        label: const Text('En auto'),
                        selected: mode == 'auto',
                        onSelected: (_) {
                          setState(() => mode = 'auto');
                          if (origin != null) calculate(origin!);
                        },
                      ),
                      TextButton.icon(
                        onPressed: useCurrentLocation,
                        icon: const Icon(Icons.my_location),
                        label: const Text('Mi ubicación'),
                      ),
                    ],
                  ),
                  if (origin == null)
                    const Text(
                      'Usa tu ubicación o toca el mapa para elegir el inicio.',
                    ),
                  if (loading) const LinearProgressIndicator(),
                  if (error != null)
                    Text(
                      error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  if (route != null)
                    Text(
                      '${(route!.distanceMeters / 1000).toStringAsFixed(1)} km · ${(route!.durationSeconds / 60).round()} min aprox.',
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
