import 'dart:math' as math;

import 'package:google_maps_flutter/google_maps_flutter.dart';

List<LatLng> decodeEncodedPolyline(String encoded) {
  final points = <LatLng>[];
  var index = 0;
  var lat = 0;
  var lng = 0;

  while (index < encoded.length) {
    final latDelta = _decodeChunk(encoded, index, (next) => index = next);
    lat += latDelta;
    final lngDelta = _decodeChunk(encoded, index, (next) => index = next);
    lng += lngDelta;
    points.add(LatLng(lat / 1e5, lng / 1e5));
  }

  return points;
}

int _decodeChunk(
  String encoded,
  int startIndex,
  void Function(int nextIndex) onDone,
) {
  var index = startIndex;
  var shift = 0;
  var result = 0;
  int byte;
  do {
    byte = encoded.codeUnitAt(index++) - 63;
    result |= (byte & 0x1f) << shift;
    shift += 5;
  } while (byte >= 0x20 && index < encoded.length);
  onDone(index);
  return (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
}

double distanceMetersBetween(LatLng a, LatLng b) {
  const earthRadiusMeters = 6371000.0;
  final dLat = _toRadians(b.latitude - a.latitude);
  final dLng = _toRadians(b.longitude - a.longitude);
  final lat1 = _toRadians(a.latitude);
  final lat2 = _toRadians(b.latitude);

  final h =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1) * math.cos(lat2) * math.sin(dLng / 2) * math.sin(dLng / 2);
  return 2 * earthRadiusMeters * math.asin(math.sqrt(h));
}

double bearingDegrees(LatLng from, LatLng to) {
  final lat1 = _toRadians(from.latitude);
  final lat2 = _toRadians(to.latitude);
  final dLng = _toRadians(to.longitude - from.longitude);
  final y = math.sin(dLng) * math.cos(lat2);
  final x =
      math.cos(lat1) * math.sin(lat2) -
      math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
  final degrees = math.atan2(y, x) * 180.0 / math.pi;
  return (degrees + 360.0) % 360.0;
}

LatLngBounds boundsForPoints(List<LatLng> points) {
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

  return LatLngBounds(
    southwest: LatLng(minLat, minLng),
    northeast: LatLng(maxLat, maxLng),
  );
}

double _toRadians(double degrees) => degrees * math.pi / 180.0;
