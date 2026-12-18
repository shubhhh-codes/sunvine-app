import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/polyline_decoder.dart';
import '../../data/prototype_stations.dart';
import '../../data/route_progress.dart';
import '../../data/route_service.dart';
import 'navigation_map_helper.dart';

class NavigationSessionController extends ChangeNotifier {
  NavigationSessionController({RouteService? routeService})
    : _routeService = routeService ?? const RouteService();

  final RouteService _routeService;
  final NavigationCameraHelper _camera = NavigationCameraHelper();
  StreamSubscription<Position>? _positionSub;
  AnimationController? _drawController;
  AnimationController? _glideController;
  TickerProvider? _vsync;
  GoogleMapController? Function()? _getMapController;
  DateTime _lastRerouteAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _isRerouting = false;

  PrototypeStation? activeStation;
  NavigationRoute? route;
  bool isLoadingRoute = false;
  bool isFollowingUser = true;
  bool arrived = false;
  LatLng? currentLocation;
  double heading = 0.0;
  double _speedMetersPerSec = 0.0;
  int _lastMatchedIndex = 0;
  int currentStepIndex = 0;
  int distanceToTurnMeters = 0;
  int remainingMeters = 0;
  int remainingSeconds = 0;
  double _drawProgress = 0.0;

  bool get isNavigating => activeStation != null && route != null;

  RouteStep? get currentStep {
    final steps = route?.steps;
    if (steps == null || steps.isEmpty) return null;
    return steps[currentStepIndex.clamp(0, steps.length - 1)];
  }

  Future<void> startNavigation({
    required PrototypeStation station,
    required LatLng origin,
    required GoogleMapController? Function() getMapController,
    required TickerProvider vsync,
  }) async {
    await stopNavigation(notify: false);
    _vsync = vsync;
    _getMapController = getMapController;
    activeStation = station;
    isLoadingRoute = true;
    isFollowingUser = true;
    arrived = false;
    currentLocation = origin;
    heading = bearingDegrees(
      origin,
      LatLng(station.latitude, station.longitude),
    );
    notifyListeners();

    try {
      final fetched = await _routeService.fetchRoute(
        origin: origin,
        destination: LatLng(station.latitude, station.longitude),
      );
      if (activeStation?.id != station.id) return;
      _applyNewRoute(fetched);
      notifyListeners();

      final controller = getMapController();
      if (controller != null && fetched.points.length >= 2) {
        await _camera.runGuarded(
          controller,
          CameraUpdate.newLatLngBounds(boundsForPoints(fetched.points), 84),
        );
      }
      _drawController?.dispose();
      await _camera.runRouteDraw(
        vsync: vsync,
        onCreated: (c) => _drawController = c,
        onTick: (p) {
          _drawProgress = p;
          notifyListeners();
        },
      );
      if (activeStation?.id != station.id) return;

      if (isFollowingUser) {
        await _animateDrivingCamera(getMapController(), force: true);
      }
      _startLocationStream();
    } catch (_) {
      await stopNavigation(notify: true);
      rethrow;
    }
  }

  void _applyNewRoute(NavigationRoute fetched) {
    route = fetched;
    isLoadingRoute = false;
    _lastMatchedIndex = 0;
    currentStepIndex = 0;
    remainingMeters = fetched.distanceMeters;
    remainingSeconds = fetched.durationSeconds;
    distanceToTurnMeters = fetched.steps.isNotEmpty
        ? fetched.steps.first.distanceMeters
        : fetched.distanceMeters;
    if (fetched.points.length >= 2) {
      heading = bearingDegrees(fetched.points.first, fetched.points[1]);
    }
  }

  void _startLocationStream() {
    _positionSub?.cancel();
    final settings = AndroidSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 3,
    );
    _positionSub = Geolocator.getPositionStream(locationSettings: settings)
        .listen((pos) {
          final next = LatLng(pos.latitude, pos.longitude);
          final nextHeading = resolveNavigationHeading(
            gpsHeading: pos.heading,
            speedMetersPerSec: pos.speed,
            previous: currentLocation,
            next: next,
            currentHeading: heading,
          );
          _speedMetersPerSec = pos.speed > 0 ? pos.speed : 0.0;
          _glideTo(next, nextHeading);
          _updateProgress(next);
          if (isFollowingUser && !arrived) {
            _animateDrivingCamera(_getMapController?.call());
          }
        });
  }

  void _glideTo(LatLng targetLoc, double targetHeading) {
    final startLoc = currentLocation ?? targetLoc;
    final startHeading = heading;
    final vsync = _vsync;
    if (vsync == null || distanceMetersBetween(startLoc, targetLoc) < 0.5) {
      currentLocation = targetLoc;
      heading = targetHeading;
      notifyListeners();
      return;
    }
    _glideController?.dispose();
    _glideController = _camera.createGlideController(
      vsync: vsync,
      startLoc: startLoc,
      targetLoc: targetLoc,
      startHeading: startHeading,
      targetHeading: targetHeading,
      onTick: (loc, nextH) {
        currentLocation = loc;
        heading = nextH;
        notifyListeners();
      },
    );
  }

  void _updateProgress(LatLng userPos) {
    final activeRoute = route;
    final station = activeStation;
    if (activeRoute == null || station == null) return;

    final match = matchRouteProgress(
      activeRoute.points,
      userPos,
      _lastMatchedIndex,
    );
    _lastMatchedIndex = match.nearestIndex;

    final dest = LatLng(station.latitude, station.longitude);
    final straightDest = distanceMetersBetween(userPos, dest).round();
    remainingMeters = match.remainingRouteMeters;

    if (activeRoute.distanceMeters > 0) {
      final ratio = (remainingMeters / activeRoute.distanceMeters).clamp(
        0.0,
        1.0,
      );
      remainingSeconds = (activeRoute.durationSeconds * ratio).round();
    }
    if (straightDest <= 40) {
      arrived = true;
      distanceToTurnMeters = 0;
      return;
    }
    if (match.distanceToRouteMeters > 60.0) {
      _maybeReroute(userPos, dest);
    }

    final stepProgress = advanceStepProgress(
      steps: activeRoute.steps,
      currentStepIndex: currentStepIndex,
      userPos: userPos,
      fallbackRemainingMeters: remainingMeters,
    );
    currentStepIndex = stepProgress.stepIndex;
    distanceToTurnMeters = stepProgress.distanceToTurnMeters;
  }

  Future<void> _maybeReroute(LatLng origin, LatLng dest) async {
    final now = DateTime.now();
    if (_isRerouting || now.difference(_lastRerouteAt).inSeconds < 5) return;
    _isRerouting = true;
    _lastRerouteAt = now;
    try {
      final stationId = activeStation?.id;
      final fetched = await _routeService.fetchRoute(
        origin: origin,
        destination: dest,
      );
      if (activeStation?.id == stationId) {
        _applyNewRoute(fetched);
        notifyListeners();
      }
    } on RouteFetchException {
      // Keep current route until next GPS fix if reroute temporarily fails.
    } finally {
      _isRerouting = false;
    }
  }

  Future<void> _animateDrivingCamera(
    GoogleMapController? controller, {
    bool force = false,
  }) => _camera.animateDriving(
    controller: controller,
    target: currentLocation,
    heading: heading,
    speedMetersPerSec: _speedMetersPerSec,
    force: force,
  );

  void onUserPanMap() {
    if (!isNavigating || _camera.isProgrammaticMove) return;
    if (isFollowingUser) {
      isFollowingUser = false;
      notifyListeners();
    }
    _camera.scheduleAutoRecenter(() {
      if (isNavigating && !isFollowingUser && !arrived) {
        recenter(_getMapController?.call());
      }
    });
  }

  Future<void> recenter(GoogleMapController? controller) async {
    _camera.cancelTimers();
    isFollowingUser = true;
    notifyListeners();
    await _animateDrivingCamera(controller, force: true);
  }

  Set<Polyline> buildPolylines() => buildNavigationPolylines(
    route: route,
    drawProgress: _drawProgress,
    currentLocation: currentLocation,
    lastMatchedIndex: _lastMatchedIndex,
  );

  Future<void> stopNavigation({bool notify = true}) async {
    await _positionSub?.cancel();
    _positionSub = null;
    _disposeTimersAndAnimations();
    activeStation = null;
    route = null;
    isLoadingRoute = arrived = false;
    isFollowingUser = true;
    _lastMatchedIndex = 0;
    _drawProgress = 0.0;
    if (notify) notifyListeners();
  }

  void _disposeTimersAndAnimations() {
    _camera.cancelTimers();
    _drawController?.dispose();
    _glideController?.dispose();
    _drawController = _glideController = null;
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    _disposeTimersAndAnimations();
    super.dispose();
  }
}
