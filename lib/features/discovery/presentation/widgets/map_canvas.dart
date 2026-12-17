import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/prototype_stations.dart';

class PrototypeMapCanvas extends StatelessWidget {
  const PrototypeMapCanvas({
    required this.stations,
    required this.selectedStationId,
    required this.onSelectStation,
    this.onMapCreated,
    super.key,
  });

  final List<PrototypeStation> stations;
  final String selectedStationId;
  final ValueChanged<PrototypeStation> onSelectStation;
  final MapCreatedCallback? onMapCreated;

  @override
  Widget build(BuildContext context) {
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
