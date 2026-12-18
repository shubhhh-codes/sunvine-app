import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sunvine_ev/features/discovery/data/polyline_decoder.dart';

void main() {
  test('decodeEncodedPolyline decodes Google standard example accurately', () {
    const encoded = '_p~iF~ps|U_ulLnnqC_mqNvxq`@';
    final points = decodeEncodedPolyline(encoded);
    expect(points.length, 3);
    expect(points[0].latitude, closeTo(38.5, 0.0001));
    expect(points[0].longitude, closeTo(-120.2, 0.0001));
    expect(points[1].latitude, closeTo(40.7, 0.0001));
    expect(points[1].longitude, closeTo(-120.95, 0.0001));
    expect(points[2].latitude, closeTo(43.252, 0.0001));
    expect(points[2].longitude, closeTo(-126.453, 0.0001));
  });

  test('distanceMetersBetween and bearingDegrees compute sane values', () {
    const origin = LatLng(22.2950, 70.7850);
    const north = LatLng(22.3050, 70.7850);
    final meters = distanceMetersBetween(origin, north);
    expect(meters, greaterThan(1000));
    expect(meters, lessThan(1200));
    expect(bearingDegrees(origin, north), closeTo(0.0, 0.5));
  });
}
