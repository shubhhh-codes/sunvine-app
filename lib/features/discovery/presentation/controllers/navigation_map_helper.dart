import 'dart:async';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../data/polyline_decoder.dart';
import '../../data/route_progress.dart';
import '../../data/route_service.dart';

class NavigationCameraHelper {
  Timer? _recenterTimer;
  Timer? _programmaticGuardTimer;
  bool isProgrammaticMove = false;
  DateTime _lastCameraUpdate = DateTime.fromMillisecondsSinceEpoch(0);

  Future<void> runGuarded(
    GoogleMapController controller,
    CameraUpdate update,
  ) async {
    isProgrammaticMove = true;
    _programmaticGuardTimer?.cancel();
    _programmaticGuardTimer = Timer(const Duration(milliseconds: 500), () {
      isProgrammaticMove = false;
    });
    await controller.animateCamera(update);
  }

  Future<void> animateDriving({
    required GoogleMapController? controller,
    required LatLng? target,
    required double heading,
    required double speedMetersPerSec,
    bool force = false,
  }) async {
    if (controller == null || target == null) return;
    final now = DateTime.now();
    if (!force && now.difference(_lastCameraUpdate).inMilliseconds < 450) {
      return;
    }
    _lastCameraUpdate = now;
    final speedFactor = ((speedMetersPerSec - 8.0) / 10.0).clamp(0.0, 1.0);
    final zoom = 17.8 - (speedFactor * 1.0);
    final tilt = 52.0 - (speedFactor * 7.0);
    await runGuarded(
      controller,
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: target,
          zoom: zoom,
          tilt: tilt,
          bearing: heading,
        ),
      ),
    );
  }

  void scheduleAutoRecenter(void Function() onRecenter) {
    _recenterTimer?.cancel();
    _recenterTimer = Timer(const Duration(seconds: 6), onRecenter);
  }

  AnimationController createGlideController({
    required TickerProvider vsync,
    required LatLng startLoc,
    required LatLng targetLoc,
    required double startHeading,
    required double targetHeading,
    required void Function(LatLng loc, double heading) onTick,
  }) {
    final anim = AnimationController(
      vsync: vsync,
      duration: const Duration(milliseconds: 700),
    );
    anim.addListener(() {
      final t = Curves.easeOutCubic.transform(anim.value);
      onTick(
        lerpLatLng(startLoc, targetLoc, t),
        lerpBearing(startHeading, targetHeading, t),
      );
    });
    anim.forward();
    return anim;
  }

  Future<void> runRouteDraw({
    required TickerProvider vsync,
    required void Function(AnimationController controller) onCreated,
    required void Function(double progress) onTick,
  }) async {
    final anim = AnimationController(
      vsync: vsync,
      duration: const Duration(milliseconds: 950),
    );
    onCreated(anim);
    final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
    curved.addListener(() => onTick(curved.value));
    await anim.forward();
    onTick(1.0);
  }

  void cancelTimers() {
    _recenterTimer?.cancel();
    _programmaticGuardTimer?.cancel();
    isProgrammaticMove = false;
  }
}

double resolveNavigationHeading({
  required double gpsHeading,
  required double speedMetersPerSec,
  required LatLng? previous,
  required LatLng next,
  required double currentHeading,
}) {
  if (gpsHeading > 0 && speedMetersPerSec > 0.8) return gpsHeading;
  if (previous != null && distanceMetersBetween(previous, next) > 1.5) {
    return bearingDegrees(previous, next);
  }
  return currentHeading;
}

Set<Polyline> buildNavigationPolylines({
  required NavigationRoute? route,
  required double drawProgress,
  required LatLng? currentLocation,
  required int lastMatchedIndex,
}) {
  if (route == null || route.points.length < 2) return const {};
  final points = route.points;
  final List<LatLng> visible;
  if (drawProgress < 1.0) {
    final count = (points.length * drawProgress).ceil().clamp(2, points.length);
    visible = points.sublist(0, count);
  } else if (currentLocation == null) {
    visible = points;
  } else {
    visible = matchRouteProgress(
      points,
      currentLocation,
      lastMatchedIndex,
    ).remainingPoints;
  }
  if (visible.length < 2) return const {};
  return {
    Polyline(
      polylineId: const PolylineId('sunvine_route_casing'),
      points: visible,
      color: SunvineColors.navy,
      width: 9,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
      jointType: JointType.round,
      zIndex: 1,
    ),
    Polyline(
      polylineId: const PolylineId('sunvine_route_inner'),
      points: visible,
      color: SunvineColors.primary,
      width: 5,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
      jointType: JointType.round,
      zIndex: 2,
    ),
  };
}
