import 'package:flutter_map/flutter_map.dart' as osm;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/sunvine_map_style.dart';
import '../../data/prototype_stations.dart';
import '../../data/station_clustering.dart';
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
    this.mapKey,
    this.hasLocationPermission = false,
    this.initialTarget,
    this.initialZoom = 13.8,
    this.mapPadding = EdgeInsets.zero,
    this.polylines = const {},
    this.navigationPuck,
    this.navigationHeading = 0.0,
    this.onCameraMoveStarted,
    this.onCameraPositionChanged,
    this.onMapCreated,
    this.osmController,
    super.key,
  });

  final GlobalKey? mapKey;
  final List<PrototypeStation> stations;
  final String selectedStationId;
  final bool hasLocationPermission;
  final LatLng? initialTarget;
  final double initialZoom;
  final EdgeInsets mapPadding;
  final Set<Polyline> polylines;
  final LatLng? navigationPuck;
  final double navigationHeading;
  final VoidCallback? onCameraMoveStarted;
  final ValueChanged<CameraPosition>? onCameraPositionChanged;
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
  GoogleMapController? _controller;
  late CameraPosition _lastCamera;
  late double _lastClusterZoom;
  DateTime _lastMoveClusterAt = DateTime.fromMillisecondsSinceEpoch(0);
  late List<MapClusterItem> _clusters;

  @override
  void initState() {
    super.initState();
    _lastCamera = CameraPosition(
      target:
          widget.initialTarget ??
          const LatLng(prototypeUserLat, prototypeUserLng),
      zoom: widget.initialZoom,
    );
    _lastClusterZoom = widget.initialZoom;
    _recomputeClusters();
  }

  @override
  void didUpdateWidget(covariant PrototypeMapCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stations != widget.stations ||
        oldWidget.selectedStationId != widget.selectedStationId) {
      _recomputeClusters();
      _ensureClusterIcons();
    }
  }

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
    _markerIcons = icons;
    _puckIcon = puck;
    await _ensureClusterIcons();
    if (mounted) setState(() {});
  }

  Future<void> _ensureClusterIcons() async {
    final icons = _markerIcons;
    if (icons == null) return;
    for (final item in _clusters) {
      if (item.isCluster) {
        await icons.getOrBuildCluster(item.count);
      }
    }
  }

  void _recomputeClusters() {
    final isNavigating = widget.navigationPuck != null;
    _clusters = isNavigating
        ? [
            for (final s in widget.stations)
              MapClusterItem(
                id: s.id,
                position: LatLng(s.latitude, s.longitude),
                stations: [s],
              ),
          ]
        : clusterStations(stations: widget.stations, zoom: _lastCamera.zoom);
  }

  Future<void> _onCameraMove(CameraPosition pos) async {
    final prevZoom = _lastCamera.zoom;
    _lastCamera = pos;
    final crossedDotThreshold =
        (prevZoom < kDotZoomThreshold) != (pos.zoom < kDotZoomThreshold);
    final zoomStep = (pos.zoom - _lastClusterZoom).abs() >= 0.5;
    final now = DateTime.now();
    if (!crossedDotThreshold &&
        (!zoomStep ||
            now.difference(_lastMoveClusterAt) <
                const Duration(milliseconds: 120))) {
      return;
    }
    _lastMoveClusterAt = now;
    _lastClusterZoom = pos.zoom;
    _recomputeClusters();
    await _ensureClusterIcons();
    if (mounted) setState(() {});
  }

  Future<void> _onCameraIdle() async {
    _lastClusterZoom = _lastCamera.zoom;
    _recomputeClusters();
    await _ensureClusterIcons();
    widget.onCameraPositionChanged?.call(_lastCamera);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (useOpenStreetMap) {
      return OsmMapCanvas(
        key: widget.mapKey,
        stations: widget.stations,
        selectedStationId: widget.selectedStationId,
        initialTarget: _lastCamera.target,
        initialZoom: _lastCamera.zoom,
        onSelectStation: widget.onSelectStation,
        onZoomChanged: (zoom) {
          _lastCamera = CameraPosition(target: _lastCamera.target, zoom: zoom);
          widget.onCameraPositionChanged?.call(_lastCamera);
        },
        mapController: widget.osmController,
      );
    }

    final brightness = Theme.of(context).brightness;
    final icons = _markerIcons;
    final isNavigating = widget.navigationPuck != null;
    final minimalDot = !isNavigating && _lastCamera.zoom < kDotZoomThreshold;
    final markers = <Marker>{
      for (final item in _clusters)
        if (item.isCluster)
          Marker(
            markerId: MarkerId(item.id),
            position: item.position,
            icon:
                icons?.clusterFor(item.count) ??
                icons?.fallbackCluster ??
                BitmapDescriptor.defaultMarker,
            anchor: const Offset(0.5, 0.5),
            zIndexInt: 3,
            onTap: () => _controller?.animateCamera(
              CameraUpdate.newLatLngZoom(
                item.position,
                (_lastCamera.zoom + 2.0).clamp(10.0, 17.0),
              ),
            ),
          )
        else
          _buildStationMarker(
            item.primaryStation,
            icons,
            minimalDot: minimalDot,
          ),
      if (widget.navigationPuck != null)
        Marker(
          markerId: const MarkerId('sunvine_nav_puck'),
          position: widget.navigationPuck!,
          rotation: widget.navigationHeading,
          flat: true,
          anchor: const Offset(0.5, 0.5),
          zIndexInt: 12,
          icon:
              _puckIcon ??
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        ),
    };

    return GoogleMap(
      key: widget.mapKey,
      initialCameraPosition: _lastCamera,
      padding: widget.mapPadding,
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
      onCameraMove: _onCameraMove,
      onCameraIdle: _onCameraIdle,
      onMapCreated: (c) {
        _controller = c;
        widget.onMapCreated?.call(c);
      },
    );
  }

  Marker _buildStationMarker(
    PrototypeStation station,
    MapMarkerIcons? icons, {
    required bool minimalDot,
  }) {
    final selected = station.id == widget.selectedStationId;
    return Marker(
      markerId: MarkerId(station.id),
      position: LatLng(station.latitude, station.longitude),
      icon:
          icons?.forStation(
            status: station.status,
            selected: selected,
            minimalDot: minimalDot,
          ) ??
          BitmapDescriptor.defaultMarkerWithHue(
            selected ? BitmapDescriptor.hueYellow : BitmapDescriptor.hueGreen,
          ),
      anchor: minimalDot ? const Offset(0.5, 0.5) : const Offset(0.5, 0.94),
      zIndexInt: selected ? 10 : 1,
      onTap: () => widget.onSelectStation(station),
    );
  }
}
