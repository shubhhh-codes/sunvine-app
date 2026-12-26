import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sunvine_ev/features/discovery/data/prototype_stations.dart';
import 'package:sunvine_ev/features/discovery/data/station_clustering.dart';
import 'package:sunvine_ev/features/discovery/presentation/controllers/map_camera_helper.dart';
import 'package:sunvine_ev/features/discovery/presentation/controllers/map_discovery_controller.dart';

void main() {
  test('clusters nearby stations when zoomed out below threshold', () {
    final clusters = clusterStations(stations: prototypeStations, zoom: 10.0);
    expect(clusters.length, lessThan(prototypeStations.length));
    expect(clusters.any((c) => c.isCluster), isTrue);
  });

  test('returns individual station items when zoomed in', () {
    final items = clusterStations(stations: prototypeStations, zoom: 14.0);
    expect(items.length, prototypeStations.length);
    expect(items.every((c) => !c.isCluster), isTrue);
  });

  test('merges adjacent grid-border stations so clusters do not overlap', () {
    final zoomedOut = clusterStations(stations: prototypeStations, zoom: 6.0);
    final total = zoomedOut.fold<int>(0, (sum, item) => sum + item.count);
    expect(total, prototypeStations.length);
    expect(zoomedOut.length, lessThanOrEqualTo(4));
  });

  test('guarantees no two clusters are closer than pill separation in dp', () {
    final items = clusterStations(stations: prototypeStations, zoom: 8.5);
    expect(items.isNotEmpty, isTrue);
    final clusters = items.where((i) => i.isCluster).toList();
    // 256 * 2^8.5 / 360 = ~257.4 dp per degree longitude.
    const dpPerDeg = 257.4;
    for (var i = 0; i < clusters.length; i++) {
      for (var j = i + 1; j < clusters.length; j++) {
        final dx =
            (clusters[i].position.longitude - clusters[j].position.longitude)
                .abs() *
            dpPerDeg;
        final dy =
            (clusters[i].position.latitude - clusters[j].position.latitude)
                .abs() *
            dpPerDeg;
        expect(dx >= 58.0 || dy >= 30.0, isTrue);
      }
    }
  });

  test('formats cluster counts compactly for large clusters', () {
    expect(formatClusterCount(7), '7');
    expect(formatClusterCount(999), '999');
    expect(formatClusterCount(1000), '1k');
    expect(formatClusterCount(1340), '1.3k');
  });

  test('formats road distance and builds dual-layer preview polylines', () {
    expect(formatDistanceAway(850), '850m away');
    expect(formatDistanceAway(3420), '3.4km away');
    final polylines = buildPreviewRoutePolylines(
      routePoints: const [LatLng(22.29, 70.78), LatLng(22.31, 70.80)],
      isDark: false,
    );
    expect(polylines.length, 2);
  });

  test('controller never shows fake straight-line distance before road route resolves', () {
    final controller = MapDiscoveryController(
      initialStations: [prototypeStations.first],
    );
    controller.setUserLocation(const LatLng(22.2950, 70.7850));
    expect(
      controller.filteredStations.first.distanceKm,
      'Calculating route...',
    );
    controller.setSelectedRoadDistance(
      prototypeStations.first.id,
      3400,
      durationSeconds: 420,
    );
    expect(controller.filteredStations.first.distanceKm, '3.4km away');
    expect(controller.filteredStations.first.etaMinutes, 7);
  });

  test('keeps distant state clusters separate at Pan-India zoom', () {
    final indiaStations = [
      prototypeStations.first,
      prototypeStations.first.copyWith(distanceKm: '—'),
    ];
    final odisha = PrototypeStation(
      id: 'od-1',
      name: 'Bhubaneswar Hub',
      address: 'Master Canteen',
      fullAddress: 'Bhubaneswar, Odisha',
      distanceKm: '—',
      connectors: const ['CCS2'],
      status: StationStatus.available,
      freePorts: 2,
      totalPorts: 2,
      maxKw: 60,
      pricePerKwh: '₹18/kWh',
      etaMinutes: 0,
      open247: true,
      isSunvineOwned: false,
      latitude: 20.2961,
      longitude: 85.8245,
      chargers: const [],
    );
    final items = clusterStations(
      stations: [...indiaStations, odisha],
      zoom: 4.8,
    );
    expect(items.length, 2);
  });
}
