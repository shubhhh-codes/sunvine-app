import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../data/prototype_stations.dart';

class PrototypeMapCanvas extends StatelessWidget {
  const PrototypeMapCanvas({
    required this.stations,
    required this.selectedStationId,
    required this.onSelectStation,
    this.mapController,
    super.key,
  });

  final List<PrototypeStation> stations;
  final String selectedStationId;
  final ValueChanged<PrototypeStation> onSelectStation;
  final MapController? mapController;

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: mapController,
      options: const MapOptions(
        initialCenter: LatLng(prototypeUserLat, prototypeUserLng),
        initialZoom: 13.8,
        minZoom: 4,
        maxZoom: 18,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.sunvine.ev.prototype',
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: const LatLng(prototypeUserLat, prototypeUserLng),
              width: 50,
              height: 50,
              child: Container(
                decoration: BoxDecoration(
                  color: SunvineColors.primary.withValues(alpha: 0.28),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: SunvineColors.navy,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: SunvineColors.primary,
                      width: 2.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.directions_car_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ),
            for (final station in stations)
              Marker(
                point: LatLng(station.latitude, station.longitude),
                width: 48,
                height: 48,
                child: GestureDetector(
                  onTap: () => onSelectStation(station),
                  child: AnimatedScale(
                    scale: station.id == selectedStationId ? 1.15 : 0.95,
                    duration: const Duration(milliseconds: 180),
                    child: Container(
                      decoration: BoxDecoration(
                        color: station.isSunvineOwned
                            ? SunvineColors.navy
                            : SunvineColors.success,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: station.id == selectedStationId
                              ? SunvineColors.primary
                              : Colors.white,
                          width: 3,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x40000712),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        station.isSunvineOwned
                            ? Icons.bolt_rounded
                            : Icons.ev_station_rounded,
                        color: station.isSunvineOwned
                            ? SunvineColors.primary
                            : Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
