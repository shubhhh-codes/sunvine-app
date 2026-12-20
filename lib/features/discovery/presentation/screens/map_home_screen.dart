import 'dart:async';

import 'package:flutter_map/flutter_map.dart' as osm;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/location_service.dart';
import '../../data/prototype_stations.dart';
import '../../data/route_service.dart';
import '../controllers/map_camera_helper.dart';
import '../controllers/map_discovery_controller.dart';
import '../controllers/navigation_controller.dart';
import '../widgets/map_canvas.dart';
import '../widgets/map_layout_breakpoints.dart';
import '../widgets/map_layout_compact.dart';
import '../widgets/map_layout_expanded.dart';
import '../widgets/map_layout_tabletop.dart';
import '../widgets/map_right_fabs.dart';
import '../widgets/nearby_stations_list.dart';
import 'station_detail_screen.dart';

class MapHomeScreen extends StatefulWidget {
  const MapHomeScreen({super.key});

  @override
  State<MapHomeScreen> createState() => _MapHomeScreenState();
}

class _MapHomeScreenState extends State<MapHomeScreen>
    with TickerProviderStateMixin {
  final LocationService _locationService = const LocationService();
  final NavigationSessionController _nav = NavigationSessionController();
  final osm.MapController _osmController = osm.MapController();
  final ValueNotifier<double> _sheetHeightNotifier = ValueNotifier(128);
  final ValueNotifier<double> _peekHeightNotifier = ValueNotifier(128);

  GoogleMapController? _mapController;
  Timer? _timeoutBannerTimer;
  bool _showTimeoutBanner = false;
  bool _didInitialFit = false;
  bool _isSheetExpanded = false;

  @override
  void initState() {
    super.initState();
    _nav.addListener(_onNavChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        MapDiscoveryScope.of(context).loadRemoteStations();
        _loadLiveLocation();
      }
    });
  }

  void _onNavChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadLiveLocation({bool showError = false}) async {
    final discovery = MapDiscoveryScope.of(context);
    final lastKnown = await _locationService.fetchLastKnownLocation();
    if (lastKnown != null && mounted) {
      discovery.setUserLocation(lastKnown);
      if (showError) {
        await _animateToLatLng(lastKnown, 14.8);
      }
    }
    try {
      final location = await _locationService.fetchCurrentLocation();
      if (!mounted) return;
      discovery.setUserLocation(location);
      await _animateToLatLng(location, 14.8);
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
    _sheetHeightNotifier.dispose();
    _peekHeightNotifier.dispose();
    _nav.removeListener(_onNavChanged);
    _nav.dispose();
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
      await _startNavigation(station);
    }
  }

  Future<void> _startNavigation(PrototypeStation station) async {
    final discovery = MapDiscoveryScope.of(context);
    discovery.setListView(false);
    discovery.selectStation(station.id);
    try {
      final origin =
          discovery.userLocation ??
          await _locationService.fetchCurrentLocation();
      if (!mounted) return;
      discovery.setUserLocation(origin);
      await _nav.startNavigation(
        station: station,
        origin: origin,
        getMapController: () => _mapController,
        vsync: this,
      );
    } on LocationAccessException catch (error) {
      if (!mounted) return;
      if (error.isTimeout) {
        discovery.markLocationTimedOut();
        _triggerTimeoutBanner(discovery);
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } on RouteFetchException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _exitNavigation() async {
    await _nav.stopNavigation();
    if (!mounted) return;
    final discovery = MapDiscoveryScope.of(context);
    final target = _nav.currentLocation ?? discovery.userLocation;
    if (target != null) {
      await _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: target, zoom: 14.4),
        ),
      );
    }
  }

  Future<void> _animateToLatLng(LatLng target, double zoom) =>
      animateMapToLatLng(
        googleController: _mapController,
        osmController: _osmController,
        target: target,
        zoom: zoom,
      );

  void _onSheetExpandChanged(bool expanded) {
    _isSheetExpanded = expanded;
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
    MapDiscoveryScope.of(context).selectStation(station.id);
    _animateToLatLng(
      LatLng(station.latitude, station.longitude),
      _isSheetExpanded ? 15.6 : 14.4,
    );
  }

  @override
  Widget build(BuildContext context) {
    final discovery = MapDiscoveryScope.of(context);
    final filtered = discovery.filteredStations;
    final layout = MapLayoutInfo.of(context);
    final pad = MediaQuery.paddingOf(context);
    final mapPadding = layout.mapPadding(pad);

    final mapWidget = PrototypeMapCanvas(
      mapKey: discovery.mapWidgetKey,
      stations: _nav.isNavigating && _nav.activeStation != null
          ? [_nav.activeStation!]
          : filtered,
      selectedStationId: discovery.selectedStationId,
      hasLocationPermission: discovery.hasLocationPermission,
      initialTarget: discovery.cameraTarget,
      initialZoom: discovery.cameraZoom,
      mapPadding: mapPadding,
      polylines: _nav.buildPolylines(),
      navigationPuck: _nav.isNavigating ? _nav.currentLocation : null,
      navigationHeading: _nav.heading,
      onCameraMoveStarted: _nav.onUserPanMap,
      onCameraPositionChanged: (pos) =>
          discovery.updateCamera(pos.target, pos.zoom),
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
              isNavigating: _nav.isNavigating,
              onLocateTap: () => _loadLiveLocation(showError: true),
              onSelectStation: _focusStation,
              onOpenStation: _openStation,
              onNavigateStation: _startNavigation,
              floatingSnackbar: snackbar,
            )
          else if (layout.isTwoPane)
            MapLayoutExpanded(
              mapWidget: mapWidget,
              discovery: discovery,
              filteredStations: filtered,
              layout: layout,
              isNavigating: _nav.isNavigating,
              onLocateTap: () => _loadLiveLocation(showError: true),
              onSelectStation: _focusStation,
              onOpenStation: _openStation,
              onNavigateStation: _startNavigation,
              floatingSnackbar: snackbar,
            )
          else
            MapLayoutCompact(
              mapWidget: mapWidget,
              discovery: discovery,
              filteredStations: filtered,
              isNavigating: _nav.isNavigating,
              sheetHeightNotifier: _sheetHeightNotifier,
              peekHeightNotifier: _peekHeightNotifier,
              onLocateTap: () => _loadLiveLocation(showError: true),
              onPageChanged: (i) => _focusStation(filtered[i]),
              onSelectStation: _focusStation,
              onOpenStation: _openStation,
              onNavigateStation: _startNavigation,
              onSheetExpandChanged: _onSheetExpandChanged,
              floatingSnackbar: snackbar,
            ),
          if (_nav.isLoadingRoute) const RouteLoadingOverlay(),
          if (_nav.isNavigating)
            NavigationOverlay(
              controller: _nav,
              onRecenter: () => _nav.recenter(_mapController),
              onExit: _exitNavigation,
            ),
        ],
      ),
    );
  }
}
