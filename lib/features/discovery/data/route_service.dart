import 'dart:convert';
import 'dart:io';

import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'polyline_decoder.dart';

class RouteFetchException implements Exception {
  const RouteFetchException(this.message);

  final String message;

  @override
  String toString() => message;
}

class RouteStep {
  const RouteStep({
    required this.instruction,
    required this.maneuver,
    required this.distanceMeters,
    required this.endLocation,
  });

  final String instruction;
  final String maneuver;
  final int distanceMeters;
  final LatLng endLocation;
}

class NavigationRoute {
  const NavigationRoute({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.steps,
  });

  final List<LatLng> points;
  final int distanceMeters;
  final int durationSeconds;
  final List<RouteStep> steps;
}

class RouteService {
  const RouteService();

  static const String _apiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');
  static const String _appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  Future<NavigationRoute> fetchRoute({
    required LatLng origin,
    required LatLng destination,
  }) async {
    if (_apiKey.isEmpty || _apiKey == 'YOUR_GOOGLE_MAPS_API_KEY') {
      throw const RouteFetchException(
        'Missing GOOGLE_MAPS_API_KEY. Set it in .env.local and rebuild.',
      );
    }

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      return await _fetchRoutesV2(client, origin, destination);
    } on SocketException {
      throw const RouteFetchException(
        'No internet connection. Connect to fetch the route.',
      );
    } finally {
      client.close(force: true);
    }
  }

  Future<NavigationRoute> _fetchRoutesV2(
    HttpClient client,
    LatLng origin,
    LatLng destination,
  ) async {
    final uri = Uri.parse(
      'https://routes.googleapis.com/directions/v2:computeRoutes',
    );
    final request = await client.postUrl(uri);
    request.headers.contentType = ContentType.json;
    request.headers.set('X-Goog-Api-Key', _apiKey);
    request.headers.set(
      'X-Goog-FieldMask',
      'routes.duration,routes.distanceMeters,routes.polyline.encodedPolyline,'
          'routes.legs.steps.navigationInstruction,'
          'routes.legs.steps.distanceMeters,'
          'routes.legs.steps.endLocation',
    );
    request.write(
      jsonEncode({
        'origin': _waypoint(origin),
        'destination': _waypoint(destination),
        'travelMode': 'DRIVE',
        'routingPreference': 'TRAFFIC_AWARE',
        'languageCode': 'en-IN',
        'units': 'METRIC',
      }),
    );

    final response = await request.close();
    final body = await utf8.decodeStream(response);
    if (response.statusCode == 403 && _appEnv != 'production') {
      return _fetchOsrmDevFallback(client, origin, destination);
    }
    if (response.statusCode != 200) {
      throw RouteFetchException(
        'Routes API error (${response.statusCode}): ${_extractError(body)}',
      );
    }

    final json = jsonDecode(body) as Map<String, dynamic>;
    final routes = json['routes'] as List<dynamic>?;
    if (routes == null || routes.isEmpty) {
      throw const RouteFetchException('No driving route found to station.');
    }
    return _parseRoutesV2(routes.first as Map<String, dynamic>);
  }

  NavigationRoute _parseRoutesV2(Map<String, dynamic> route) {
    final poly = route['polyline'] as Map<String, dynamic>;
    final points = decodeEncodedPolyline(poly['encodedPolyline'] as String);
    final distance = (route['distanceMeters'] as num?)?.toInt() ?? 0;
    final durationStr = route['duration'] as String? ?? '0s';
    final duration = int.tryParse(durationStr.replaceAll('s', '')) ?? 0;
    final legs = route['legs'] as List<dynamic>? ?? const [];
    final steps = <RouteStep>[];

    if (legs.isNotEmpty) {
      final leg = legs.first as Map<String, dynamic>;
      final rawSteps = leg['steps'] as List<dynamic>? ?? const [];
      for (final raw in rawSteps) {
        final s = raw as Map<String, dynamic>;
        final nav = s['navigationInstruction'] as Map<String, dynamic>?;
        final end =
            (s['endLocation'] as Map<String, dynamic>?)?['latLng']
                as Map<String, dynamic>?;
        if (end == null) continue;
        steps.add(
          RouteStep(
            instruction: nav?['instructions'] as String? ?? 'Continue straight',
            maneuver: nav?['maneuver'] as String? ?? 'STRAIGHT',
            distanceMeters: (s['distanceMeters'] as num?)?.toInt() ?? 0,
            endLocation: LatLng(
              (end['latitude'] as num).toDouble(),
              (end['longitude'] as num).toDouble(),
            ),
          ),
        );
      }
    }

    return NavigationRoute(
      points: points,
      distanceMeters: distance,
      durationSeconds: duration,
      steps: steps,
    );
  }

  Future<NavigationRoute> _fetchOsrmDevFallback(
    HttpClient client,
    LatLng origin,
    LatLng destination,
  ) async {
    final path =
        '/route/v1/driving/'
        '${origin.longitude},${origin.latitude};'
        '${destination.longitude},${destination.latitude}';
    final uri = Uri.https('router.project-osrm.org', path, {
      'overview': 'full',
      'geometries': 'polyline',
      'steps': 'true',
    });
    final request = await client.getUrl(uri);
    final response = await request.close();
    final body = await utf8.decodeStream(response);
    if (response.statusCode != 200) {
      throw RouteFetchException(
        'OSRM dev route error (${response.statusCode}).',
      );
    }

    final json = jsonDecode(body) as Map<String, dynamic>;
    if (json['code'] != 'Ok') {
      throw RouteFetchException('OSRM route failed: ${json['code']}');
    }
    final routes = json['routes'] as List<dynamic>? ?? const [];
    if (routes.isEmpty) {
      throw const RouteFetchException('No driving route found to station.');
    }
    return _parseOsrmRoute(routes.first as Map<String, dynamic>, destination);
  }

  NavigationRoute _parseOsrmRoute(
    Map<String, dynamic> route,
    LatLng destination,
  ) {
    final points = decodeEncodedPolyline(route['geometry'] as String);
    final distance = (route['distance'] as num?)?.round() ?? 0;
    final duration = (route['duration'] as num?)?.round() ?? 0;
    final legs = route['legs'] as List<dynamic>? ?? const [];
    final steps = <RouteStep>[];

    if (legs.isNotEmpty) {
      final rawSteps =
          (legs.first as Map<String, dynamic>)['steps'] as List<dynamic>? ??
          const [];
      for (var i = 0; i < rawSteps.length; i++) {
        final s = rawSteps[i] as Map<String, dynamic>;
        final maneuver = s['maneuver'] as Map<String, dynamic>? ?? const {};
        final type = (maneuver['type'] as String? ?? 'continue').toLowerCase();
        if (type == 'arrive') continue;
        final modifier = (maneuver['modifier'] as String? ?? '').toLowerCase();
        final road = (s['name'] as String? ?? '').trim();
        final endLocation = _nextStepLocation(rawSteps, i, destination);
        steps.add(
          RouteStep(
            instruction: _osrmInstruction(type, modifier, road),
            maneuver: _osrmManeuver(type, modifier),
            distanceMeters: (s['distance'] as num?)?.round() ?? 0,
            endLocation: endLocation,
          ),
        );
      }
    }

    return NavigationRoute(
      points: points,
      distanceMeters: distance,
      durationSeconds: duration,
      steps: steps,
    );
  }

  LatLng _nextStepLocation(List<dynamic> rawSteps, int i, LatLng fallback) {
    if (i + 1 >= rawSteps.length) return fallback;
    final nextStep = rawSteps[i + 1] as Map<String, dynamic>;
    final nextManeuver = nextStep['maneuver'] as Map<String, dynamic>?;
    final loc = nextManeuver?['location'] as List<dynamic>?;
    if (loc == null || loc.length < 2) return fallback;
    return LatLng((loc[1] as num).toDouble(), (loc[0] as num).toDouble());
  }

  String _osrmInstruction(String type, String modifier, String road) {
    final action = switch (type) {
      'depart' => 'Head',
      'roundabout' || 'rotary' => 'Enter roundabout',
      'merge' => 'Merge',
      'fork' => 'Keep',
      'end of road' => 'Turn',
      _ when modifier.contains('uturn') => 'Make a U-turn',
      _ when modifier.contains('left') || modifier.contains('right') => 'Turn',
      _ => 'Continue',
    };
    final dir = modifier.isNotEmpty && !modifier.contains('uturn')
        ? ' $modifier'
        : '';
    final onto = road.isNotEmpty ? ' onto $road' : '';
    return '$action$dir$onto'.trim();
  }

  String _osrmManeuver(String type, String modifier) {
    if (modifier.contains('uturn')) return 'UTURN_LEFT';
    if (type.contains('roundabout') || type.contains('rotary')) {
      return 'ROUNDABOUT_RIGHT';
    }
    if (modifier == 'slight left') return 'TURN_SLIGHT_LEFT';
    if (modifier == 'slight right') return 'TURN_SLIGHT_RIGHT';
    if (modifier == 'sharp left') return 'TURN_SHARP_LEFT';
    if (modifier == 'sharp right') return 'TURN_SHARP_RIGHT';
    if (modifier.contains('left')) return 'TURN_LEFT';
    if (modifier.contains('right')) return 'TURN_RIGHT';
    if (type == 'merge') return 'MERGE';
    return 'STRAIGHT';
  }

  Map<String, dynamic> _waypoint(LatLng point) => {
    'location': {
      'latLng': {'latitude': point.latitude, 'longitude': point.longitude},
    },
  };

  String _extractError(String body) {
    try {
      final parsed = jsonDecode(body) as Map<String, dynamic>;
      final err = parsed['error'] as Map<String, dynamic>?;
      return err?['message'] as String? ?? body;
    } on FormatException {
      return body;
    }
  }
}
