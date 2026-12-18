import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'polyline_decoder.dart';
import 'route_service.dart';

class RouteMatchResult {
  const RouteMatchResult({
    required this.nearestIndex,
    required this.distanceToRouteMeters,
    required this.remainingRouteMeters,
    required this.remainingPoints,
  });

  final int nearestIndex;
  final double distanceToRouteMeters;
  final int remainingRouteMeters;
  final List<LatLng> remainingPoints;
}

RouteMatchResult matchRouteProgress(
  List<LatLng> points,
  LatLng userPos,
  int lastIndex,
) {
  if (points.isEmpty) {
    return RouteMatchResult(
      nearestIndex: 0,
      distanceToRouteMeters: 0,
      remainingRouteMeters: 0,
      remainingPoints: [userPos],
    );
  }
  if (points.length == 1) {
    final d = distanceMetersBetween(userPos, points.first);
    return RouteMatchResult(
      nearestIndex: 0,
      distanceToRouteMeters: d,
      remainingRouteMeters: d.round(),
      remainingPoints: [userPos, points.first],
    );
  }

  final start = (lastIndex - 3).clamp(0, points.length - 1);
  final end = (lastIndex + 25).clamp(0, points.length - 1);

  var bestIdx = start;
  var bestDist = double.infinity;
  for (var i = start; i <= end; i++) {
    final d = distanceMetersBetween(userPos, points[i]);
    if (d < bestDist) {
      bestDist = d;
      bestIdx = i;
    }
  }

  if (bestDist > 45.0) {
    for (var i = 0; i < points.length; i++) {
      final d = distanceMetersBetween(userPos, points[i]);
      if (d < bestDist) {
        bestDist = d;
        bestIdx = i;
      }
    }
  }

  var remainingMeters = 0.0;
  final List<LatLng> remaining;
  if (bestIdx >= points.length - 1) {
    remainingMeters = distanceMetersBetween(userPos, points.last);
    remaining = [userPos, points.last];
  } else {
    remainingMeters += distanceMetersBetween(userPos, points[bestIdx + 1]);
    for (var i = bestIdx + 1; i < points.length - 1; i++) {
      remainingMeters += distanceMetersBetween(points[i], points[i + 1]);
    }
    remaining = [userPos, ...points.sublist(bestIdx + 1)];
  }

  return RouteMatchResult(
    nearestIndex: bestIdx,
    distanceToRouteMeters: bestDist,
    remainingRouteMeters: remainingMeters.round(),
    remainingPoints: remaining,
  );
}

LatLng lerpLatLng(LatLng a, LatLng b, double t) {
  final clamped = t.clamp(0.0, 1.0);
  return LatLng(
    a.latitude + (b.latitude - a.latitude) * clamped,
    a.longitude + (b.longitude - a.longitude) * clamped,
  );
}

double lerpBearing(double from, double to, double t) {
  final clamped = t.clamp(0.0, 1.0);
  var delta = ((to - from + 540.0) % 360.0) - 180.0;
  if (delta == -180.0 && to > from) delta = 180.0;
  return (from + delta * clamped + 360.0) % 360.0;
}

({int stepIndex, int distanceToTurnMeters}) advanceStepProgress({
  required List<RouteStep> steps,
  required int currentStepIndex,
  required LatLng userPos,
  required int fallbackRemainingMeters,
}) {
  if (steps.isEmpty) {
    return (stepIndex: 0, distanceToTurnMeters: fallbackRemainingMeters);
  }
  var idx = currentStepIndex.clamp(0, steps.length - 1);
  while (idx < steps.length - 1 &&
      distanceMetersBetween(userPos, steps[idx].endLocation) <= 35) {
    idx++;
  }
  final turnDist = distanceMetersBetween(
    userPos,
    steps[idx].endLocation,
  ).round();
  return (stepIndex: idx, distanceToTurnMeters: turnDist);
}
