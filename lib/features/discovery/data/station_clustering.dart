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

/// Zoom threshold below which singletons render as minimal dots and nearby
/// stations merge into clusters.
const double kDotZoomThreshold = 12.5;

/// Formats cluster counts compactly (e.g., 1300 -> "1.3k").
String formatClusterCount(int count) {
  if (count < 1000) return '$count';
  final k = count / 1000.0;
  final formatted = k.toStringAsFixed(1);
  return formatted.endsWith('.0')
      ? '${formatted.substring(0, formatted.length - 2)}k'
      : '${formatted}k';
}

/// Groups nearby stations into non-overlapping clusters when zoomed out.
///
/// Uses Mercator dp-space distance at [zoom] so pills and dots never overlap
/// on screen, and progressively split apart as the user zooms in.
List<MapClusterItem> clusterStations({
  required List<PrototypeStation> stations,
  required double zoom,
  double clusterZoomThreshold = kDotZoomThreshold,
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

  final dpPerDegLng = 256.0 * math.pow(2.0, zoom).toDouble() / 360.0;
  final groups = <List<PrototypeStation>>[
    for (final s in stations) [s],
  ];
  final lats = <double>[for (final s in stations) s.latitude];
  final lngs = <double>[for (final s in stations) s.longitude];

  bool overlaps(int a, int b) {
    final avgLatRad = ((lats[a] + lats[b]) * 0.5) * math.pi / 180.0;
    final cosLat = math.cos(avgLatRad).abs().clamp(0.2, 1.0);
    final dxDp = (lngs[a] - lngs[b]).abs() * dpPerDegLng;
    final dyDp = (lats[a] - lats[b]).abs() * (dpPerDegLng / cosLat);

    final aCluster = groups[a].length > 1;
    final bCluster = groups[b].length > 1;
    final isFarZoom = zoom < 7.0;
    if (aCluster && bCluster) {
      return isFarZoom
          ? (dxDp < 44.0 && dyDp < 24.0)
          : (dxDp < 58.0 && dyDp < 30.0);
    }
    if (aCluster || bCluster) {
      return isFarZoom
          ? (dxDp < 28.0 && dyDp < 18.0)
          : (dxDp < 34.0 && dyDp < 22.0);
    }
    return dxDp < 16.0 && dyDp < 16.0;
  }

  // Repeat greedy merge until no two remaining items overlap on screen.
  var changed = true;
  while (changed) {
    changed = false;
    for (var i = 0; i < groups.length; i++) {
      if (groups[i].isEmpty) continue;
      for (var j = i + 1; j < groups.length; j++) {
        if (groups[j].isEmpty) continue;
        if (!overlaps(i, j)) continue;

        final countA = groups[i].length;
        final countB = groups[j].length;
        final total = countA + countB;
        lats[i] = (lats[i] * countA + lats[j] * countB) / total;
        lngs[i] = (lngs[i] * countA + lngs[j] * countB) / total;
        groups[i].addAll(groups[j]);
        groups[j].clear();
        changed = true;
      }
    }
  }

  final result = <MapClusterItem>[];
  for (var i = 0; i < groups.length; i++) {
    final group = groups[i];
    if (group.isEmpty) continue;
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
      final key =
          '${lats[i].toStringAsFixed(3)}_${lngs[i].toStringAsFixed(3)}_${group.length}';
      result.add(
        MapClusterItem(
          id: 'cluster_$key',
          position: LatLng(lats[i], lngs[i]),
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
