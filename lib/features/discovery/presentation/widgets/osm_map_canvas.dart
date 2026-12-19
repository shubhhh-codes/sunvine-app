import 'package:flutter_map/flutter_map.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../data/prototype_stations.dart';
import '../../data/station_clustering.dart';
import 'map_marker_icons.dart';

class OsmMapCanvas extends StatefulWidget {
  const OsmMapCanvas({
    required this.stations,
    required this.selectedStationId,
    required this.onSelectStation,
    this.initialTarget,
    this.initialZoom = 13.8,
    this.onZoomChanged,
    this.mapController,
    super.key,
  });

  final List<PrototypeStation> stations;
  final String selectedStationId;
  final ValueChanged<PrototypeStation> onSelectStation;
  final gmaps.LatLng? initialTarget;
  final double initialZoom;
  final ValueChanged<double>? onZoomChanged;
  final MapController? mapController;

  @override
  State<OsmMapCanvas> createState() => _OsmMapCanvasState();
}

class _OsmMapCanvasState extends State<OsmMapCanvas> {
  late double _zoom;
  late List<MapClusterItem> _clusters;

  @override
  void initState() {
    super.initState();
    _zoom = widget.initialZoom;
    _clusters = clusterStations(stations: widget.stations, zoom: _zoom);
  }

  @override
  void didUpdateWidget(covariant OsmMapCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stations != widget.stations ||
        oldWidget.selectedStationId != widget.selectedStationId) {
      _clusters = clusterStations(stations: widget.stations, zoom: _zoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final center = widget.initialTarget != null
        ? LatLng(
            widget.initialTarget!.latitude,
            widget.initialTarget!.longitude,
          )
        : const LatLng(prototypeUserLat, prototypeUserLng);

    final ordered = [..._clusters]
      ..sort((a, b) {
        final aSel =
            !a.isCluster && a.primaryStation.id == widget.selectedStationId;
        final bSel =
            !b.isCluster && b.primaryStation.id == widget.selectedStationId;
        if (aSel == bSel) return 0;
        return aSel ? 1 : -1; // Selected renders last (highest z-order).
      });

    final bounds = widget.stations.length > 1
        ? LatLngBounds.fromPoints([
            for (final s in widget.stations) LatLng(s.latitude, s.longitude),
          ])
        : null;

    return FlutterMap(
      mapController: widget.mapController,
      options: MapOptions(
        initialCenter: center,
        initialZoom: _zoom,
        initialCameraFit: bounds == null
            ? null
            : CameraFit.bounds(
                bounds: bounds,
                padding: const EdgeInsets.all(64),
              ),
        minZoom: 4,
        maxZoom: 18,
        onMapEvent: (event) {
          if (event is MapEventMoveEnd || event is MapEventFlingAnimationEnd) {
            final newZoom = event.camera.zoom;
            if ((newZoom - _zoom).abs() > 0.15) {
              setState(() {
                _zoom = newZoom;
                _clusters = clusterStations(
                  stations: widget.stations,
                  zoom: _zoom,
                );
              });
              widget.onZoomChanged?.call(_zoom);
            }
          }
        },
      ),
      children: [
        ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.78,
            0.14,
            0.08,
            0,
            12,
            0.10,
            0.80,
            0.10,
            0,
            12,
            0.10,
            0.14,
            0.76,
            0,
            10,
            0,
            0,
            0,
            1,
            0,
          ]),
          child: TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.sunvine.ev.dev',
          ),
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: const LatLng(prototypeUserLat, prototypeUserLng),
              width: 48,
              height: 48,
              child: _UserLocationMarker(),
            ),
            for (final item in ordered)
              if (item.isCluster)
                Marker(
                  point: LatLng(
                    item.position.latitude,
                    item.position.longitude,
                  ),
                  width: 48,
                  height: 48,
                  child: GestureDetector(
                    onTap: () => widget.mapController?.move(
                      LatLng(item.position.latitude, item.position.longitude),
                      (_zoom + 2.0).clamp(10.0, 17.0),
                    ),
                    child: _ClusterBadge(count: item.count),
                  ),
                )
              else
                _buildStationMarker(item.primaryStation),
          ],
        ),
      ],
    );
  }

  Marker _buildStationMarker(PrototypeStation station) {
    final selected = station.id == widget.selectedStationId;
    final fill = selected
        ? SunvineColors.primary
        : MapMarkerIcons.colorForStatus(station.status);
    return Marker(
      point: LatLng(station.latitude, station.longitude),
      width: selected ? 52 : 44,
      height: selected ? 52 : 44,
      child: GestureDetector(
        onTap: () => widget.onSelectStation(station),
        child: AnimatedScale(
          scale: selected ? 1.15 : 0.95,
          duration: const Duration(milliseconds: 180),
          child: Container(
            decoration: BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? SunvineColors.navy : Colors.white,
                width: selected ? 3 : 2.5,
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
              station.status == StationStatus.offline
                  ? Icons.power_off_rounded
                  : Icons.bolt_rounded,
              color: selected ? SunvineColors.navy : Colors.white,
              size: selected ? 24 : 20,
            ),
          ),
        ),
      ),
    );
  }
}

class _ClusterBadge extends StatelessWidget {
  const _ClusterBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SunvineColors.navy,
        shape: BoxShape.circle,
        border: Border.all(color: SunvineColors.primary, width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000712),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        '$count',
        style: const TextStyle(
          color: SunvineColors.primary,
          fontWeight: FontWeight.w800,
          fontSize: 15,
        ),
      ),
    );
  }
}

class _UserLocationMarker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SunvineColors.primary.withValues(alpha: 0.28),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: SunvineColors.navy,
          shape: BoxShape.circle,
          border: Border.all(color: SunvineColors.primary, width: 2.5),
        ),
        child: const Icon(
          Icons.directions_car_rounded,
          color: Colors.white,
          size: 15,
        ),
      ),
    );
  }
}
