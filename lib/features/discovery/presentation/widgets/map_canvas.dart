import 'package:flutter_map/flutter_map.dart' as osm;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/prototype_stations.dart';
import 'osm_map_canvas.dart';

const String _googleMapsApiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');
const bool _forceOsm = bool.fromEnvironment('USE_OSM');

bool get useOpenStreetMap => _forceOsm || _googleMapsApiKey.isEmpty;

class PrototypeMapCanvas extends StatelessWidget {
  const PrototypeMapCanvas({
    required this.stations,
    required this.selectedStationId,
    required this.onSelectStation,
    this.onMapCreated,
    this.osmController,
    super.key,
  });

  final List<PrototypeStation> stations;
  final String selectedStationId;
  final ValueChanged<PrototypeStation> onSelectStation;
  final MapCreatedCallback? onMapCreated;
  final osm.MapController? osmController;

  @override
  Widget build(BuildContext context) {
    if (useOpenStreetMap) {
      return OsmMapCanvas(
        stations: stations,
        selectedStationId: selectedStationId,
        onSelectStation: onSelectStation,
        mapController: osmController,
      );
    }

    final markers = <Marker>{
      const Marker(
        markerId: MarkerId('user_location'),
        position: LatLng(prototypeUserLat, prototypeUserLng),
        infoWindow: InfoWindow(title: 'Your Location'),
      ),
      for (final station in stations)
        Marker(
          markerId: MarkerId(station.id),
          position: LatLng(station.latitude, station.longitude),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            station.isSunvineOwned
                ? BitmapDescriptor.hueGreen
                : BitmapDescriptor.hueAzure,
          ),
          zIndexInt: station.id == selectedStationId ? 2 : 1,
          infoWindow: InfoWindow(
            title: station.name,
            snippet: station.isSunvineOwned
                ? 'Sunvine • ${station.distanceKm}'
                : 'Partner • Directions only (${station.distanceKm})',
          ),
          onTap: () => onSelectStation(station),
        ),
    };

    return GoogleMap(
      initialCameraPosition: const CameraPosition(
        target: LatLng(prototypeUserLat, prototypeUserLng),
        zoom: 13.8,
      ),
      markers: markers,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: false,
      myLocationButtonEnabled: false,
      onMapCreated: onMapCreated,
    );
  }
}
