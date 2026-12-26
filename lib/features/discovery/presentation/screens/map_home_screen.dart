import 'dart:async';

import 'package:flutter_map/flutter_map.dart' as osm;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/location_service.dart';
import '../../data/prototype_stations.dart';
import '../controllers/map_camera_helper.dart';
import '../controllers/map_discovery_controller.dart';
import '../sheets/place_search_sheet.dart';
import '../widgets/map_canvas.dart';
import '../widgets/map_layout_breakpoints.dart';
import '../widgets/map_layout_compact.dart';
import '../widgets/map_layout_expanded.dart';
import '../widgets/map_layout_tabletop.dart';
import '../widgets/map_right_fabs.dart';
import 'station_detail_screen.dart';

class MapHomeScreen extends StatefulWidget {
  const MapHomeScreen({super.key});

  @override
  State<MapHomeScreen> createState() => _MapHomeScreenState();
}

class _MapHomeScreenState extends State<MapHomeScreen>
    with TickerProviderStateMixin {
  final LocationService _locationService = const LocationService();
  final osm.MapController _osmController = osm.MapController();
  final ValueNotifier<double> _sheetHeightNotifier = ValueNotifier(128);
  final ValueNotifier<double> _peekHeightNotifier = ValueNotifier(128);

  GoogleMapController? _mapController;
  Timer? _timeoutBannerTimer;
  Timer? _autoFetchTimer;
  bool _showTimeoutBanner = false;
  bool _didInitialFit = false;
  final PreviewRouteCache _routeCache = PreviewRouteCache();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        MapDiscoveryScope.of(context).loadRemoteStations();
        _loadLiveLocation();
      }
    });
  }

  Future<void> _loadLiveLocation({bool showError = false}) async {
    final discovery = MapDiscoveryScope.of(context);
    final lastKnown = await _locationService.fetchLastKnownLocation();
    if (lastKnown != null && mounted) {
      discovery.setUserLocation(lastKnown);
      unawaited(
        discovery.loadRemoteStations(
          lat: lastKnown.latitude,
          lng: lastKnown.longitude,
        ),
      );
      if (showError) await _animateToLatLng(lastKnown, 14.8);
    }
    try {
      final location = await _locationService.fetchCurrentLocation();
      if (!mounted) return;
      discovery.setUserLocation(location);
      await _animateToLatLng(location, 14.8);
      await discovery.loadRemoteStations(
        lat: location.latitude,
        lng: location.longitude,
      );
      _refreshPreviewRoute(discovery);
    } on LocationAccessException catch (error) {
      if (!mounted) return;
      if (error.isTimeout) {
        discovery.markLocationTimedOut();
        _triggerTimeoutBanner(discovery);
        return;
      }
      if (!showError) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message),
          action: SnackBarAction(
            label: 'Settings',
            onPressed: _locationService.openSettings,
          ),
        ),
      );
    }
  }

  void _triggerTimeoutBanner(MapDiscoveryController discovery) {
    if (!discovery.locationTimedOut) return;
    discovery.consumeLocationTimeout();
    _timeoutBannerTimer?.cancel();
    setState(() => _showTimeoutBanner = true);
    _timeoutBannerTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _showTimeoutBanner = false);
    });
  }

  @override
  void dispose() {
    _timeoutBannerTimer?.cancel();
    _autoFetchTimer?.cancel();
    _sheetHeightNotifier.dispose();
    _peekHeightNotifier.dispose();
    _osmController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _openStation(PrototypeStation station) async {
    final shouldNavigate = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => StationDetailScreen(station: station),
      ),
    );
    if (shouldNavigate == true && mounted) {
      await openStationDirections(context, station);
    }
  }

  Future<void> _searchVisibleArea() async {
    final d = MapDiscoveryScope.of(context);
    final b = await _mapController?.getVisibleRegion();
    await d.loadRemoteStations(
      lat: d.cameraTarget.latitude,
      lng: d.cameraTarget.longitude,
      minLat: b?.southwest.latitude,
      maxLat: b?.northeast.latitude,
      minLng: b?.southwest.longitude,
      maxLng: b?.northeast.longitude,
    );
  }

  void _openPlaceSearch() {
    final discovery = MapDiscoveryScope.of(context);
    showMapPlaceSearchFlow(
      context: context,
      biasLat: discovery.cameraTarget.latitude,
      biasLng: discovery.cameraTarget.longitude,
      onSelectLocation: (loc) async {
        final target = LatLng(loc.latitude, loc.longitude);
        discovery.updateCamera(target, 13.5);
        await _animateToLatLng(target, 13.5);
        await discovery.loadRemoteStations(
          lat: loc.latitude,
          lng: loc.longitude,
        );
      },
    );
  }

  Future<void> _animateToLatLng(LatLng target, double zoom) =>
      animateMapToLatLng(
        googleController: _mapController,
        osmController: _osmController,
        target: target,
        zoom: zoom,
      );

  void _onSheetExpandChanged(bool expanded) {
    final discovery = MapDiscoveryScope.of(context);
    final filtered = discovery.filteredStations;
    if (filtered.isEmpty) return;
    final s = filtered.firstWhere(
      (x) => x.id == discovery.selectedStationId,
      orElse: () => filtered.first,
    );
    _animateToLatLng(LatLng(s.latitude, s.longitude), expanded ? 15.6 : 14.0);
  }

  void _focusStation(PrototypeStation station) {
    final d = MapDiscoveryScope.of(context);
    if (_routeCache.stationId != station.id) _routeCache.clear();
    d.openDetailStage(station.id);
    _refreshPreviewRoute(d, target: station);
  }

  Future<void> _refreshPreviewRoute(
    MapDiscoveryController d, {
    PrototypeStation? target,
  }) => refreshPreviewRouteForDiscovery(
    cache: _routeCache,
    origin: d.userLocation,
    stations: d.filteredStations,
    selectedStationId: d.selectedStationId,
    mapController: _mapController,
    onRoadDistance: d.setSelectedRoadDistance,
    isMounted: () => mounted,
    onUiUpdate: () => setState(() {}),
    target: target,
  );

  @override
  Widget build(BuildContext context) {
    final discovery = MapDiscoveryScope.of(context);
    final filtered = discovery.filteredStations;
    final layout = MapLayoutInfo.of(context);
    final pad = MediaQuery.paddingOf(context);
    final mapPadding = layout.mapPadding(pad);

    final mapWidget = PrototypeMapCanvas(
      mapKey: discovery.mapWidgetKey,
      stations: filtered,
      selectedStationId: discovery.selectedStationId,
      hasLocationPermission: discovery.hasLocationPermission,
      initialTarget: discovery.cameraTarget,
      initialZoom: discovery.cameraZoom,
      mapPadding: mapPadding,
      polylines: discovery.flowStage == MapFlowStage.detail
          ? buildPreviewRoutePolylines(
              routePoints: _routeCache.points,
              isDark: Theme.of(context).brightness == Brightness.dark,
            )
          : const {},
      onCameraMoveStarted: discovery.markAreaSearchNeeded,
      onCameraPositionChanged: (pos) {
        discovery.updateCamera(pos.target, pos.zoom);
        if (discovery.flowStage == MapFlowStage.detail) return;
        _autoFetchTimer?.cancel();
        _autoFetchTimer = Timer(const Duration(milliseconds: 550), () {
          if (mounted) _searchVisibleArea();
        });
      },
      osmController: _osmController,
      onMapCreated: (controller) {
        _mapController = controller;
        if (!_didInitialFit && filtered.isNotEmpty) {
          _didInitialFit = true;
          fitGoogleMapToStations(controller, filtered);
        }
      },
      onSelectStation: _focusStation,
    );

    final snackbar = _showTimeoutBanner
        ? FloatingTimeoutSnackbar(
            onRetry: () {
              setState(() => _showTimeoutBanner = false);
              _loadLiveLocation(showError: true);
            },
          )
        : null;

    return Scaffold(
      body: Stack(
        children: [
          if (layout.isTabletop)
            MapLayoutTabletop(
              mapWidget: mapWidget,
              discovery: discovery,
              filteredStations: filtered,
              hingeBounds: layout.horizontalHinge!,
              isNavigating: false,
              onLocateTap: () => _loadLiveLocation(showError: true),
              onSelectStation: _focusStation,
              onOpenStation: _openStation,
              onNavigateStation: (s) => openStationDirections(context, s),
              floatingSnackbar: snackbar,
            )
          else if (layout.isTwoPane)
            MapLayoutExpanded(
              mapWidget: mapWidget,
              discovery: discovery,
              filteredStations: filtered,
              layout: layout,
              isNavigating: false,
              onLocateTap: () => _loadLiveLocation(showError: true),
              onSelectStation: _focusStation,
              onOpenStation: _openStation,
              onNavigateStation: (s) => openStationDirections(context, s),
              floatingSnackbar: snackbar,
            )
          else
            MapLayoutCompact(
              mapWidget: mapWidget,
              discovery: discovery,
              filteredStations: filtered,
              isNavigating: false,
              sheetHeightNotifier: _sheetHeightNotifier,
              peekHeightNotifier: _peekHeightNotifier,
              onLocateTap: () => _loadLiveLocation(showError: true),
              onPageChanged: (i) => _focusStation(filtered[i]),
              onSelectStation: _focusStation,
              onOpenStation: _openStation,
              onNavigateStation: (s) => openStationDirections(context, s),
              onSearchTap: _openPlaceSearch,
              onSheetExpandChanged: _onSheetExpandChanged,
              floatingSnackbar: snackbar,
            ),
        ],
      ),
    );
  }
}
