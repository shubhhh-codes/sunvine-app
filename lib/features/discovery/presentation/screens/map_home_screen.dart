import 'package:flutter_map/flutter_map.dart' as osm;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:latlong2/latlong.dart' as latlong;
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../data/location_service.dart';
import '../../data/prototype_stations.dart';
import '../../data/route_service.dart';
import '../controllers/navigation_controller.dart';
import '../widgets/map_canvas.dart';
import '../widgets/map_home_overlays.dart';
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
  final PageController _carouselController = PageController(
    viewportFraction: 0.88,
  );
  final LocationService _locationService = const LocationService();
  final NavigationSessionController _nav = NavigationSessionController();
  final osm.MapController _osmController = osm.MapController();
  GoogleMapController? _mapController;
  LatLng? _userLocation;
  bool _hasLocationPermission = false;
  bool _isResolvingLocation = true;
  String _selectedVehicle = '2-Wheeler';
  bool _onlyAvailable = true;
  bool _onlyFast = false;
  bool _onlySunvineOwned = false;
  bool _isListView = false;
  String _selectedStationId = prototypeStations.first.id;

  @override
  void initState() {
    super.initState();
    _nav.addListener(_onNavChanged);
    _loadLiveLocation();
  }

  void _onNavChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadLiveLocation() async {
    final lastKnown = await _locationService.fetchLastKnownLocation();
    if (lastKnown != null && mounted) {
      setState(() {
        _userLocation = lastKnown;
        _hasLocationPermission = true;
        _isResolvingLocation = false;
      });
    }
    try {
      final location = await _locationService.fetchCurrentLocation();
      if (!mounted) return;
      setState(() {
        _userLocation = location;
        _hasLocationPermission = true;
        _isResolvingLocation = false;
      });
      await _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(location, 14.4),
      );
    } on LocationAccessException catch (error) {
      if (!mounted) return;
      setState(() => _isResolvingLocation = false);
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

  @override
  void dispose() {
    _nav.removeListener(_onNavChanged);
    _nav.dispose();
    _carouselController.dispose();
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
    setState(() {
      _isListView = false;
      _selectedStationId = station.id;
    });
    try {
      final origin =
          _userLocation ?? await _locationService.fetchCurrentLocation();
      if (!mounted) return;
      setState(() {
        _userLocation = origin;
        _hasLocationPermission = true;
      });
      await _nav.startNavigation(
        station: station,
        origin: origin,
        getMapController: () => _mapController,
        vsync: this,
      );
    } on LocationAccessException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } on RouteFetchException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  Future<void> _exitNavigation() async {
    await _nav.stopNavigation();
    final target = _nav.currentLocation ?? _userLocation;
    if (target != null) {
      await _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: target, zoom: 14.4),
        ),
      );
    }
  }

  void _focusStation(PrototypeStation station) {
    setState(() => _selectedStationId = station.id);
    if (useOpenStreetMap) {
      _osmController.move(
        latlong.LatLng(station.latitude, station.longitude),
        14.4,
      );
      return;
    }
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(station.latitude, station.longitude),
        14.4,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = prototypeStations.where((s) {
      if (_onlyAvailable && !s.available) return false;
      if (_onlyFast && !s.connectors.contains('DC')) return false;
      if (_onlySunvineOwned && !s.isSunvineOwned) return false;
      return true;
    }).toList();
    final cardHeight = (MediaQuery.of(context).size.height * 0.21).clamp(
      152.0,
      174.0,
    );

    return Scaffold(
      body: Stack(
        children: [
          if (_isListView)
            NearbyStationsListView(
              stations: filtered,
              onBack: () => setState(() => _isListView = false),
              onOpenStation: _openStation,
              onNavigateStation: _startNavigation,
            )
          else if (_isResolvingLocation && _userLocation == null)
            const Center(
              child: CircularProgressIndicator(color: SunvineColors.navy),
            )
          else
            PrototypeMapCanvas(
              stations: _nav.isNavigating && _nav.activeStation != null
                  ? [_nav.activeStation!]
                  : filtered,
              selectedStationId: _selectedStationId,
              hasLocationPermission: _hasLocationPermission,
              initialTarget: _userLocation,
              polylines: _nav.buildPolylines(),
              navigationPuck: _nav.isNavigating ? _nav.currentLocation : null,
              navigationHeading: _nav.heading,
              onCameraMoveStarted: _nav.onUserPanMap,
              osmController: _osmController,
              onMapCreated: (controller) {
                _mapController = controller;
                final target = _userLocation;
                if (target != null) {
                  controller.animateCamera(
                    CameraUpdate.newLatLngZoom(target, 14.4),
                  );
                }
              },
              onSelectStation: (s) {
                _focusStation(s);
                final idx = filtered.indexOf(s);
                if (idx >= 0 && _carouselController.hasClients) {
                  _carouselController.animateToPage(
                    idx,
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                  );
                }
              },
            ),
          if (_nav.isLoadingRoute) const RouteLoadingOverlay(),
          if (_nav.isNavigating)
            NavigationOverlay(
              controller: _nav,
              onRecenter: () => _nav.recenter(_mapController),
              onExit: _exitNavigation,
            ),
          if (!_isListView && !_nav.isNavigating)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: MapTopOverlay(
                selectedVehicle: _selectedVehicle,
                onlyAvailable: _onlyAvailable,
                onlyFast: _onlyFast,
                onlySunvineOwned: _onlySunvineOwned,
                onVehicleChanged: (v) => setState(() => _selectedVehicle = v),
                onToggleAvailable: () =>
                    setState(() => _onlyAvailable = !_onlyAvailable),
                onToggleFast: () => setState(() => _onlyFast = !_onlyFast),
                onToggleSunvineOwned: () =>
                    setState(() => _onlySunvineOwned = !_onlySunvineOwned),
              ),
            ),
          if (!_isListView && !_nav.isNavigating)
            Positioned(
              left: 14,
              bottom: cardHeight + 22,
              child: MyLocationFab(onTap: _loadLiveLocation),
            ),
          if (!_isListView && !_nav.isNavigating)
            Positioned(
              right: 14,
              bottom: cardHeight + 22,
              child: MapRightFabs(
                onListTap: () => setState(() => _isListView = true),
              ),
            ),
          if (!_isListView && !_nav.isNavigating && filtered.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 12,
              child: StationCarouselOverlay(
                stations: filtered,
                controller: _carouselController,
                cardHeight: cardHeight,
                onPageChanged: (i) => _focusStation(filtered[i]),
                onOpenStation: _openStation,
                onNavigateStation: _startNavigation,
              ),
            ),
          if (_isListView)
            Positioned(
              right: 16,
              bottom: 16,
              child: MapBackToMapFab(
                onTap: () => setState(() => _isListView = false),
              ),
            ),
        ],
      ),
    );
  }
}
