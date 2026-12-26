import '../../../core/network/sunvine_api_client.dart';
import 'prototype_stations.dart';

class PlaceSuggestionModel {
  const PlaceSuggestionModel({
    required this.placeId,
    required this.title,
    required this.subtitle,
  });

  final String placeId;
  final String title;
  final String subtitle;

  factory PlaceSuggestionModel.fromJson(Map<String, dynamic> json) {
    return PlaceSuggestionModel(
      placeId: json['placeId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
    );
  }
}

class PlaceLocationModel {
  const PlaceLocationModel({
    required this.placeId,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String placeId;
  final String name;
  final double latitude;
  final double longitude;
}

class StationsRepository {
  StationsRepository({SunvineApiClient? apiClient})
    : _api = apiClient ?? SunvineApiClient();

  final SunvineApiClient _api;

  Future<List<PrototypeStation>> fetchStations({
    double? lat,
    double? lng,
    double? minLat,
    double? maxLat,
    double? minLng,
    double? maxLng,
    int? limit,
    bool sunvineOnly = false,
  }) async {
    final params = <String>[];
    if (lat != null && lng != null) {
      params.add('lat=$lat');
      params.add('lng=$lng');
    }
    if (minLat != null && maxLat != null && minLng != null && maxLng != null) {
      params.add('minLat=$minLat');
      params.add('maxLat=$maxLat');
      params.add('minLng=$minLng');
      params.add('maxLng=$maxLng');
    }
    if (limit != null) {
      params.add('limit=$limit');
    }
    if (sunvineOnly) {
      params.add('sunvineOnly=true');
    }
    final query = params.isEmpty ? '' : '?${params.join('&')}';
    final res = await _api.getJson('/v1/stations$query');
    final list = res['stations'] as List<dynamic>? ?? const [];
    return list.whereType<Map<String, dynamic>>().map(_mapStation).toList();
  }

  /// Fetches stations across wide multi-state/All-India viewports by querying
  /// regional sub-bounds in parallel so per-query backend caps do not hide
  /// distant states like Gujarat, Odisha, or South India.
  Future<List<PrototypeStation>> fetchStationsForViewport({
    double? lat,
    double? lng,
    double? minLat,
    double? maxLat,
    double? minLng,
    double? maxLng,
    bool sunvineOnly = false,
  }) async {
    if (minLat == null || maxLat == null || minLng == null || maxLng == null) {
      return fetchStations(
        lat: lat,
        lng: lng,
        limit: 500,
        sunvineOnly: sunvineOnly,
      );
    }
    final latSpan = (maxLat - minLat).abs();
    final lngSpan = (maxLng - minLng).abs();
    if (latSpan <= 6.0 && lngSpan <= 6.0) {
      return fetchStations(
        lat: lat,
        lng: lng,
        minLat: minLat,
        maxLat: maxLat,
        minLng: minLng,
        maxLng: maxLng,
        limit: 500,
        sunvineOnly: sunvineOnly,
      );
    }

    final rows = latSpan > 14.0 ? 4 : 3;
    final cols = lngSpan > 14.0 ? 4 : 3;
    final dLat = latSpan / rows;
    final dLng = lngSpan / cols;
    final futures = <Future<List<PrototypeStation>>>[];
    for (var r = 0; r < rows; r++) {
      final cMinLat = minLat + r * dLat;
      final cMaxLat = cMinLat + dLat;
      for (var c = 0; c < cols; c++) {
        final cMinLng = minLng + c * dLng;
        final cMaxLng = cMinLng + dLng;
        futures.add(
          fetchStations(
            lat: (cMinLat + cMaxLat) / 2,
            lng: (cMinLng + cMaxLng) / 2,
            minLat: cMinLat,
            maxLat: cMaxLat,
            minLng: cMinLng,
            maxLng: cMaxLng,
            limit: 300,
            sunvineOnly: sunvineOnly,
          ).catchError((_) => const <PrototypeStation>[]),
        );
      }
    }
    final batches = await Future.wait(futures);
    final byId = <String, PrototypeStation>{};
    for (final batch in batches) {
      for (final s in batch) {
        byId.putIfAbsent(s.id, () => s);
      }
    }
    if (byId.isEmpty) {
      return fetchStations(
        lat: lat,
        lng: lng,
        minLat: minLat,
        maxLat: maxLat,
        minLng: minLng,
        maxLng: maxLng,
        sunvineOnly: sunvineOnly,
      );
    }
    return byId.values.toList();
  }

  Future<List<PlaceSuggestionModel>> autocompletePlaces(
    String input, {
    double? lat,
    double? lng,
  }) async {
    final params = <String>['input=${Uri.encodeQueryComponent(input.trim())}'];
    if (lat != null && lng != null) {
      params.add('lat=$lat');
      params.add('lng=$lng');
    }
    final res = await _api.getJson(
      '/v1/places/autocomplete?${params.join('&')}',
    );
    final list = res['suggestions'] as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(PlaceSuggestionModel.fromJson)
        .where((s) => s.placeId.isNotEmpty)
        .toList();
  }

  Future<PlaceLocationModel?> getPlaceLocation(String placeId) async {
    final res = await _api.getJson(
      '/v1/places/details?placeId=${Uri.encodeQueryComponent(placeId)}',
    );
    final p = res['place'] as Map<String, dynamic>?;
    if (p == null) return null;
    final lat = (p['latitude'] as num?)?.toDouble();
    final lng = (p['longitude'] as num?)?.toDouble();
    if (lat == null || lng == null) return null;
    return PlaceLocationModel(
      placeId: p['placeId']?.toString() ?? placeId,
      name: p['name']?.toString() ?? 'Selected Location',
      latitude: lat,
      longitude: lng,
    );
  }

  Future<void> suggestStation({
    required String name,
    required String address,
    required String city,
    required double latitude,
    required double longitude,
    String connectorTypes = 'CCS2',
    String? notes,
  }) async {
    await _api.postJson('/v1/stations/suggest', {
      'name': name.trim(),
      'address': address.trim(),
      'city': city.trim(),
      'latitude': latitude,
      'longitude': longitude,
      'connectorTypes': connectorTypes.trim(),
      if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
    });
  }

  PrototypeStation _mapStation(Map<String, dynamic> json) {
    final isSunvine = json['is_sunvine_owned'] == true;
    final rawConnectors = json['connectors'] as List<dynamic>? ?? const [];
    final connectors = rawConnectors.whereType<Map<String, dynamic>>().toList();
    final freeCount = connectors
        .where((c) => c['status'] == 'Available' && c['chargerOnline'] == true)
        .length;
    final maxKw = connectors.fold<int>(
      0,
      (prev, c) => ((c['maxKw'] as num?)?.toInt() ?? 0) > prev
          ? ((c['maxKw'] as num?)?.toInt() ?? 0)
          : prev,
    );
    final distMeters = (json['distance_m'] as num?)?.toInt();
    final distLabel = distMeters == null
        ? 'Nearby'
        : '${(distMeters / 1000).toStringAsFixed(1)}km away';

    final ratePaise = (json['energy_rate_paise_per_kwh'] as num?)?.toInt();
    final priceLabel = !isSunvine
        ? 'Directions Only'
        : ratePaise != null
        ? '₹${(ratePaise / 100).toStringAsFixed(2)}/kWh'
        : 'Tariff at station';

    return PrototypeStation(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'EV Charging Station',
      address: json['address']?.toString() ?? '',
      fullAddress: '${json['address'] ?? ''}, ${json['city'] ?? ''}',
      distanceKm: distLabel,
      connectors: connectors.isEmpty
          ? const ['Public']
          : connectors
                .map((c) => c['connectorType']?.toString() ?? 'Unknown')
                .toSet()
                .toList(),
      status: !isSunvine
          ? StationStatus.offline
          : (freeCount > 0 ? StationStatus.available : StationStatus.offline),
      freePorts: freeCount,
      totalPorts: connectors.length,
      maxKw: maxKw,
      pricePerKwh: priceLabel,
      etaMinutes: 0,
      open247: false,
      isSunvineOwned: isSunvine,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      logoUrl: _cleanLogoUrl(json['logo_url'] ?? json['logoUrl']),
      chargers: connectors.map((c) {
        final kw = (c['maxKw'] as num?)?.toInt() ?? 0;
        final cType = c['connectorType']?.toString() ?? 'Unknown';
        final powerKind = cType.toUpperCase().contains('CCS') || kw >= 22
            ? 'DC'
            : 'AC';
        return PrototypeCharger(
          name: 'Gun #${c['connectorIndex'] ?? 1}',
          type: powerKind,
          powerKw: kw > 0 ? '${kw}kW' : '—',
          pricePerKwh: isSunvine ? priceLabel : 'Public',
          connectorType: cType,
          lastUsed: c['chargerOnline'] == true ? 'Online' : 'Offline',
          compatible: isSunvine,
        );
      }).toList(),
    );
  }

  String? _cleanLogoUrl(Object? raw) {
    final value = raw?.toString().trim();
    if (value == null || value.isEmpty) return null;
    if (value.startsWith('https://') || value.startsWith('http://')) {
      return value;
    }
    return null;
  }
}
