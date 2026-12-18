import 'package:flutter_map/flutter_map.dart' as osm;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/sunvine_map_style.dart';
import '../../data/prototype_stations.dart';
import 'map_marker_icons.dart';
import 'navigation_puck_icon.dart';
import 'osm_map_canvas.dart';

const String _googleMapsApiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');
const bool _forceOsm = bool.fromEnvironment('USE_OSM');

bool get useOpenStreetMap => _forceOsm || _googleMapsApiKey.isEmpty;

class PrototypeMapCanvas extends StatefulWidget {
  const PrototypeMapCanvas({
    required this.stations,
    required this.selectedStationId,
    required this.onSelectStation,
    this.hasLocationPermission = false,
    this.initialTarget,
    this.polylines = const {},
    this.navigationPuck,
    this.navigationHeading = 0.0,
    this.onCameraMoveStarted,
    this.onMapCreated,
    this.osmController,
    super.key,
  });

  final List<PrototypeStation> stations;
  final String selectedStationId;
  final bool hasLocationPermission;
  final LatLng? initialTarget;
  final Set<Polyline> polylines;
  final LatLng? navigationPuck;
  final double navigationHeading;
  final VoidCallback? onCameraMoveStarted;
  final ValueChanged<PrototypeStation> onSelectStation;
  final MapCreatedCallback? onMapCreated;
  final osm.MapController? osmController;

  @override
  State<PrototypeMapCanvas> createState() => _PrototypeMapCanvasState();
}

class _PrototypeMapCanvasState extends State<PrototypeMapCanvas> {
  MapMarkerIcons? _markerIcons;
  BitmapDescriptor? _puckIcon;
  double? _loadedPixelRatio;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ratio = MediaQuery.devicePixelRatioOf(context);
    if (_loadedPixelRatio != ratio) {
      _loadedPixelRatio = ratio;
      _loadIcons(ratio);
    }
  }

  Future<void> _loadIcons(double ratio) async {
    final icons = await MapMarkerIcons.load(pixelRatio: ratio);
    final puck = await buildNavigationPuckIcon(pixelRatio: ratio);
    if (!mounted) return;
    setState(() {
      _markerIcons = icons;
      _puckIcon = puck;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (useOpenStreetMap) {
      return OsmMapCanvas(
        stations: widget.stations,
        selectedStationId: widget.selectedStationId,
        onSelectStation: widget.onSelectStation,
        mapController: widget.osmController,
      );
    }

    final brightness = MediaQuery.platformBrightnessOf(context);
    final icons = _markerIcons;
    final markers = <Marker>{
      for (final station in widget.stations)
        Marker(
          markerId: MarkerId(station.id),
          position: LatLng(station.latitude, station.longitude),
          icon:
              icons?.forStation(
                isSunvineOwned: station.isSunvineOwned,
                selected: station.id == widget.selectedStationId,
              ) ??
              BitmapDescriptor.defaultMarkerWithHue(
                station.isSunvineOwned
                    ? BitmapDescriptor.hueGreen
                    : BitmapDescriptor.hueAzure,
              ),
          anchor: const Offset(0.5, 0.94),
          zIndexInt: station.id == widget.selectedStationId ? 2 : 1,
          infoWindow: InfoWindow(
            title: station.name,
            snippet: station.isSunvineOwned
                ? 'Sunvine • ${station.distanceKm}'
                : 'Partner • Directions only (${station.distanceKm})',
          ),
          onTap: () => widget.onSelectStation(station),
        ),
      if (widget.navigationPuck != null)
        Marker(
          markerId: const MarkerId('sunvine_nav_puck'),
          position: widget.navigationPuck!,
          rotation: widget.navigationHeading,
          flat: true,
          anchor: const Offset(0.5, 0.5),
          zIndexInt: 5,
          icon:
              _puckIcon ??
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ),
    };

    final isNavigating = widget.navigationPuck != null;
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target:
            widget.initialTarget ??
            const LatLng(prototypeUserLat, prototypeUserLng),
        zoom: 13.8,
      ),
      style: sunvineMapStyleFor(brightness),
      markers: markers,
      polylines: widget.polylines,
      myLocationEnabled: widget.hasLocationPermission && !isNavigating,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: isNavigating,
      buildingsEnabled: true,
      onCameraMoveStarted: widget.onCameraMoveStarted,
      onMapCreated: widget.onMapCreated,
    );
  }
}
