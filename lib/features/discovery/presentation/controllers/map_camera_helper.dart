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

typedef RoadDistanceEntry = ({int distanceMeters, int durationSeconds});

/// Formats a distance in meters as a compact UI label (e.g. "3.4km away").
String formatDistanceAway(int meters) {
  if (meters < 1000) return '${meters}m away';
  return '${(meters / 1000).toStringAsFixed(1)}km away';
}

/// Applies exact Google road distance when available; never shows straight-line estimates.
PrototypeStation applyEffectiveStationDistance(
  PrototypeStation station, {
  required Map<String, RoadDistanceEntry> roadDistances,
  required String selectedStationId,
}) {
  final entry = roadDistances[station.id];
  if (entry != null) {
    final eta = entry.durationSeconds > 0
        ? (entry.durationSeconds / 60).ceil().clamp(1, 999)
        : station.etaMinutes;
    return station.copyWith(
      distanceKm: formatDistanceAway(entry.distanceMeters),
      etaMinutes: eta,
    );
  }
  if (station.id == selectedStationId) {
    return station.copyWith(distanceKm: 'Calculating route...');
  }
  return station.copyWith(distanceKm: '—');
}

Future<bool> populateRoadDistanceMatrix({
  required LatLng? origin,
  required List<PrototypeStation> stations,
  required Map<String, RoadDistanceEntry> roadDistances,
}) async {
  if (origin == null || stations.isEmpty) return false;
  final pending = stations
      .where((s) => !roadDistances.containsKey(s.id))
      .take(25)
      .toList();
  if (pending.isEmpty) return false;
  final matrix = await const RouteService().fetchRouteMatrix(
    origin: origin,
    destinations: [for (final s in pending) LatLng(s.latitude, s.longitude)],
  );
  if (matrix.isEmpty) return false;
  for (final entry in matrix.entries) {
    if (entry.key < pending.length) {
      roadDistances[pending[entry.key].id] = entry.value;
    }
  }
  return true;
}

bool matchesStationFilters(
  PrototypeStation s, {
  required bool onlyAvailable,
  required bool onlyFast,
  required bool onlySunvineOwned,
  required String? connectorFilter,
  required int minPowerKw,
  required double? maxDistanceKm,
}) {
  if (onlyAvailable && !s.available) return false;
  if (onlyFast && !s.connectors.contains('DC')) return false;
  if (onlySunvineOwned && !s.isSunvineOwned) return false;
  if (connectorFilter != null) {
    final q = connectorFilter.toUpperCase();
    final hasType = s.connectors.any((c) => c.toUpperCase().contains(q));
    final hasCharger = s.chargers.any(
      (c) => c.connectorType.toUpperCase().contains(q),
    );
    if (!hasType && !hasCharger) return false;
  }
  if (minPowerKw > 0 && s.maxKw < minPowerKw) return false;
  if (maxDistanceKm != null) {
    final m = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(s.distanceKm);
    final km = m == null ? null : double.tryParse(m.group(1)!);
    if (km != null && km > maxDistanceKm) return false;
  }
  return true;
}

Set<Polyline> buildPreviewRoutePolylines({
  required List<LatLng> routePoints,
  required bool isDark,
}) {
  if (routePoints.length < 2) return const {};
  final haloColor = isDark ? const Color(0x66060D18) : const Color(0xAAFFFFFF);
  final primaryColor = isDark ? SunvineColors.primary : const Color(0xFF1A73E8);
  return {
    Polyline(
      polylineId: const PolylineId('sunvine_preview_route_halo'),
      points: routePoints,
      color: haloColor,
      width: 9,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
      jointType: JointType.round,
      zIndex: 1,
    ),
    Polyline(
      polylineId: const PolylineId('sunvine_preview_route'),
      points: routePoints,
      color: primaryColor,
      width: 5,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
      jointType: JointType.round,
      zIndex: 2,
    ),
  };
}

class PreviewRouteCache {
  List<LatLng> points = const [];
  int? distanceMeters;
  int? durationSeconds;
  String? stationId;
  String _lastKey = '';
  final Map<String, NavigationRoute> _byKey = {};

  void clear() {
    points = const [];
    distanceMeters = null;
    durationSeconds = null;
    stationId = null;
    _lastKey = '';
  }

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
        : '${origin.latitude.toStringAsFixed(5)},${origin.longitude.toStringAsFixed(5)}:${st.id}';
    if (key == _lastKey) return false;
    _lastKey = key;
    if (key.isEmpty) {
      clear();
      return true;
    }
    final cached = _byKey[key];
    final route = cached ?? await fetchRoadRoute(origin: origin, station: st);
    if (route != null) _byKey[key] = route;
    if (_lastKey != key) return false;
    points = route?.points ?? const [];
    distanceMeters = route?.distanceMeters;
    durationSeconds = route?.durationSeconds;
    stationId = route == null ? null : st?.id;
    return true;
  }
}

Future<void> refreshPreviewRouteForDiscovery({
  required PreviewRouteCache cache,
  required LatLng? origin,
  required List<PrototypeStation> stations,
  required String selectedStationId,
  required GoogleMapController? mapController,
  required void Function(String? id, int? meters, {int? durationSeconds})
  onRoadDistance,
  required bool Function() isMounted,
  required VoidCallback onUiUpdate,
  PrototypeStation? target,
}) async {
  final ok = await cache.refresh(
    origin: origin,
    stations: stations,
    selectedStationId: selectedStationId,
    target: target,
  );
  if (!ok || !isMounted()) return;
  onRoadDistance(
    cache.stationId,
    cache.distanceMeters,
    durationSeconds: cache.durationSeconds,
  );
  onUiUpdate();
  await fitGoogleMapToRouteBounds(mapController, cache.points);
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

Future<NavigationRoute?> fetchRoadRoute({
  required LatLng? origin,
  required PrototypeStation? station,
}) async {
  if (origin == null || station == null) return null;
  try {
    return await const RouteService().fetchRoute(
      origin: origin,
      destination: LatLng(station.latitude, station.longitude),
    );
  } on RouteFetchException {
    return null;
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
  final visible = await googleController.getVisibleRegion();
  final alreadyVisible =
      visible.contains(LatLng(minLat, minLng)) &&
      visible.contains(LatLng(maxLat, maxLng));
  if (alreadyVisible) return;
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
