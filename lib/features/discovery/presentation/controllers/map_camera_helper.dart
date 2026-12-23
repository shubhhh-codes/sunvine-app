import 'package:flutter_map/flutter_map.dart' as osm;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:latlong2/latlong.dart' as latlong;
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/platform/sunvine_platform_bridge.dart';
import '../../data/prototype_stations.dart';
import '../../data/route_service.dart';
import '../../data/station_clustering.dart';
import '../widgets/map_canvas.dart';

Set<Polyline> buildPreviewRoutePolylines({
  required List<LatLng> routePoints,
  required bool isDark,
}) {
  if (routePoints.length < 2) return const {};
  final color = isDark ? SunvineColors.primary : SunvineColors.navy;
  return {
    Polyline(
      polylineId: const PolylineId('sunvine_preview_route'),
      points: routePoints,
      color: color,
      width: 5,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
      jointType: JointType.round,
    ),
  };
}

class PreviewRouteCache {
  List<LatLng> points = const [];
  String _lastKey = '';

  Future<bool> refresh({
    required LatLng? origin,
    required List<PrototypeStation> stations,
    required String selectedStationId,
    PrototypeStation? target,
  }) async {
    final st =
        target ?? stations.where((s) => s.id == selectedStationId).firstOrNull;
    final key = (origin == null || st == null)
        ? ''
        : '${origin.latitude.toStringAsFixed(3)},${origin.longitude.toStringAsFixed(3)}:${st.id}';
    if (key == _lastKey) return false;
    _lastKey = key;
    if (key.isEmpty) {
      points = const [];
      return true;
    }
    final next = await fetchRoadPreviewPoints(origin: origin, station: st);
    if (_lastKey != key) return false;
    points = next;
    return true;
  }
}

Future<void> openStationDirections(
  BuildContext context,
  PrototypeStation station,
) async {
  final url =
      'https://www.google.com/maps/dir/?api=1&destination=${station.latitude},${station.longitude}';
  final ok = await SunvinePlatformBridge.openExternalUrl(url);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open Google Maps directions.')),
    );
  }
}

Future<List<LatLng>> fetchRoadPreviewPoints({
  required LatLng? origin,
  required PrototypeStation? station,
}) async {
  if (origin == null || station == null) return const [];
  try {
    final route = await const RouteService().fetchRoute(
      origin: origin,
      destination: LatLng(station.latitude, station.longitude),
    );
    return route.points;
  } on RouteFetchException {
    return const [];
  }
}

Future<void> animateMapToLatLng({
  required GoogleMapController? googleController,
  required osm.MapController osmController,
  required LatLng target,
  required double zoom,
}) async {
  if (useOpenStreetMap) {
    osmController.move(latlong.LatLng(target.latitude, target.longitude), zoom);
    return;
  }
  await googleController?.animateCamera(
    CameraUpdate.newLatLngZoom(target, zoom),
  );
}

Future<void> fitGoogleMapToRouteBounds(
  GoogleMapController? googleController,
  List<LatLng> points,
) async {
  if (googleController == null || points.length < 2) return;
  var minLat = points.first.latitude;
  var maxLat = points.first.latitude;
  var minLng = points.first.longitude;
  var maxLng = points.first.longitude;
  for (final p in points) {
    if (p.latitude < minLat) minLat = p.latitude;
    if (p.latitude > maxLat) maxLat = p.latitude;
    if (p.longitude < minLng) minLng = p.longitude;
    if (p.longitude > maxLng) maxLng = p.longitude;
  }
  await googleController.animateCamera(
    CameraUpdate.newLatLngBounds(
      LatLngBounds(
        southwest: LatLng(minLat, minLng),
        northeast: LatLng(maxLat, maxLng),
      ),
      72,
    ),
  );
}

Future<void> fitGoogleMapToStations(
  GoogleMapController googleController,
  List<PrototypeStation> stations,
) async {
  final bounds = computeStationsBounds(stations);
  if (bounds == null) return;
  if (stations.length == 1) {
    await googleController.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(stations.first.latitude, stations.first.longitude),
        14.4,
      ),
    );
    return;
  }
  await googleController.animateCamera(
    CameraUpdate.newLatLngBounds(bounds, 64),
  );
}
