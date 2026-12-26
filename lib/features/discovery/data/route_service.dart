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
        'routingPreference': 'TRAFFIC_UNAWARE',
        'polylineQuality': 'HIGH_QUALITY',
        'languageCode': 'en-IN',
        'units': 'METRIC',
      }),
    );

    final response = await request.close();
    final body = await utf8.decodeStream(response);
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

  /// Fetches exact Google Maps driving distance and duration for [destinations].
  Future<Map<int, ({int distanceMeters, int durationSeconds})>>
  fetchRouteMatrix({
    required LatLng origin,
    required List<LatLng> destinations,
  }) async {
    if (destinations.isEmpty ||
        _apiKey.isEmpty ||
        _apiKey == 'YOUR_GOOGLE_MAPS_API_KEY') {
      return const {};
    }
    final batch = destinations.take(25).toList();
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final uri = Uri.parse(
        'https://routes.googleapis.com/distanceMatrix/v2:computeRouteMatrix',
      );
      final request = await client.postUrl(uri);
      request.headers.contentType = ContentType.json;
      request.headers.set('X-Goog-Api-Key', _apiKey);
      request.headers.set(
        'X-Goog-FieldMask',
        'originIndex,destinationIndex,distanceMeters,duration,condition',
      );
      request.write(
        jsonEncode({
          'origins': [
            {'waypoint': _waypoint(origin)},
          ],
          'destinations': [
            for (final d in batch) {'waypoint': _waypoint(d)},
          ],
          'travelMode': 'DRIVE',
          'routingPreference': 'TRAFFIC_UNAWARE',
          'units': 'METRIC',
        }),
      );
      final response = await request.close();
      final body = await utf8.decodeStream(response);
      if (response.statusCode != 200) return const {};
      final rows = jsonDecode(body) as List<dynamic>? ?? const [];
      final out = <int, ({int distanceMeters, int durationSeconds})>{};
      for (final raw in rows) {
        final row = raw as Map<String, dynamic>;
        if (row['condition'] != 'ROUTE_EXISTS') continue;
        final idx = (row['destinationIndex'] as num?)?.toInt();
        final dist = (row['distanceMeters'] as num?)?.toInt();
        final durStr = row['duration'] as String? ?? '0s';
        final dur = int.tryParse(durStr.replaceAll('s', '')) ?? 0;
        if (idx != null && dist != null) {
          out[idx] = (distanceMeters: dist, durationSeconds: dur);
        }
      }
      return out;
    } on SocketException {
      return const {};
    } finally {
      client.close(force: true);
    }
  }
}
