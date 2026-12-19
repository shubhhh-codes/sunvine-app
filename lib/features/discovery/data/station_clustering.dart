import 'dart:math' as math;

import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'prototype_stations.dart';

/// Represents either a single station or a cluster of nearby stations.
class MapClusterItem {
  const MapClusterItem({
    required this.id,
    required this.position,
    required this.stations,
  });

  final String id;
  final LatLng position;
  final List<PrototypeStation> stations;

  bool get isCluster => stations.length > 1;
  int get count => stations.length;
  PrototypeStation get primaryStation => stations.first;
}

/// Groups nearby stations into clusters when the map is zoomed out.
List<MapClusterItem> clusterStations({
  required List<PrototypeStation> stations,
  required double zoom,
  double clusterZoomThreshold = 12.5,
}) {
  if (stations.isEmpty) return const [];
  if (zoom >= clusterZoomThreshold) {
    return [
      for (final s in stations)
        MapClusterItem(
          id: s.id,
          position: LatLng(s.latitude, s.longitude),
          stations: [s],
        ),
    ];
  }

  // Grid cell size in degrees scales inversely with zoom level.
  final cellSize = 18.0 / math.pow(2.0, zoom).toDouble();
  final buckets = <String, List<PrototypeStation>>{};
  for (final station in stations) {
    final gx = (station.latitude / cellSize).floor();
    final gy = (station.longitude / cellSize).floor();
    final key = '$gx:$gy';
    buckets.putIfAbsent(key, () => []).add(station);
  }

  final result = <MapClusterItem>[];
  for (final entry in buckets.entries) {
    final group = entry.value;
    if (group.length == 1) {
      final s = group.first;
      result.add(
        MapClusterItem(
          id: s.id,
          position: LatLng(s.latitude, s.longitude),
          stations: group,
        ),
      );
    } else {
      var latSum = 0.0;
      var lngSum = 0.0;
      for (final s in group) {
        latSum += s.latitude;
        lngSum += s.longitude;
      }
      result.add(
        MapClusterItem(
          id: 'cluster_${entry.key}_${group.length}',
          position: LatLng(latSum / group.length, lngSum / group.length),
          stations: group,
        ),
      );
    }
  }
  return result;
}

/// Computes a [LatLngBounds] enclosing all [stations], or null if empty.
LatLngBounds? computeStationsBounds(List<PrototypeStation> stations) {
  if (stations.isEmpty) return null;
  var minLat = stations.first.latitude;
  var maxLat = stations.first.latitude;
  var minLng = stations.first.longitude;
  var maxLng = stations.first.longitude;
  for (final s in stations.skip(1)) {
    if (s.latitude < minLat) minLat = s.latitude;
    if (s.latitude > maxLat) maxLat = s.latitude;
    if (s.longitude < minLng) minLng = s.longitude;
    if (s.longitude > maxLng) maxLng = s.longitude;
  }
  return LatLngBounds(
    southwest: LatLng(minLat, minLng),
    northeast: LatLng(maxLat, maxLng),
  );
}
