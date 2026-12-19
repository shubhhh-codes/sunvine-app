import 'package:flutter_map/flutter_map.dart' as osm;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:latlong2/latlong.dart' as latlong;

import '../../data/prototype_stations.dart';
import '../../data/station_clustering.dart';
import '../widgets/map_canvas.dart';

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

Future<void> fitMapToStations({
  required GoogleMapController? googleController,
  required osm.MapController osmController,
  required List<PrototypeStation> stations,
}) async {
  final bounds = computeStationsBounds(stations);
  if (googleController == null || bounds == null) return;
  if (stations.length == 1) {
    await animateMapToLatLng(
      googleController: googleController,
      osmController: osmController,
      target: LatLng(stations.first.latitude, stations.first.longitude),
      zoom: 14.4,
    );
    return;
  }
  await googleController.animateCamera(
    CameraUpdate.newLatLngBounds(bounds, 64),
  );
}
