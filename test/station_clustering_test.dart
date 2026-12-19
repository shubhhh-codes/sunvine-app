import 'package:flutter_test/flutter_test.dart';
import 'package:sunvine_ev/features/discovery/data/prototype_stations.dart';
import 'package:sunvine_ev/features/discovery/data/station_clustering.dart';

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
}
