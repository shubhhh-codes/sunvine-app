import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sunvine_ev/features/discovery/data/route_progress.dart';

void main() {
  test('lerpBearing takes shortest arc across 0/360 boundary', () {
    expect(lerpBearing(350, 10, 0.5), closeTo(0.0, 0.01));
    expect(lerpBearing(10, 350, 0.5), closeTo(0.0, 0.01));
    expect(lerpBearing(90, 180, 0.5), closeTo(135.0, 0.01));
  });

  test('lerpLatLng interpolates midpoint accurately', () {
    const a = LatLng(22.2800, 70.7700);
    const b = LatLng(22.3000, 70.7900);
    final mid = lerpLatLng(a, b, 0.5);
    expect(mid.latitude, closeTo(22.2900, 0.00001));
    expect(mid.longitude, closeTo(70.7800, 0.00001));
  });

  test(
    'matchRouteProgress tracks monotonic progress and off-route distance',
    () {
      const route = [
        LatLng(22.2800, 70.7800),
        LatLng(22.2850, 70.7800),
        LatLng(22.2900, 70.7800),
      ];

      final onRoute = matchRouteProgress(
        route,
        const LatLng(22.2849, 70.7800),
        0,
      );
      expect(onRoute.nearestIndex, 1);
      expect(onRoute.distanceToRouteMeters, lessThan(20));
      expect(onRoute.remainingRouteMeters, greaterThan(500));
      expect(onRoute.remainingPoints.length, 2);

      final offRoute = matchRouteProgress(
        route,
        const LatLng(22.2850, 70.7820),
        1,
      );
      expect(offRoute.distanceToRouteMeters, greaterThan(100));
    },
  );
}
