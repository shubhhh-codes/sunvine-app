import '../../../core/network/sunvine_api_client.dart';
import 'prototype_stations.dart';

class StationsRepository {
  StationsRepository({SunvineApiClient? apiClient})
    : _api = apiClient ?? SunvineApiClient();

  final SunvineApiClient _api;

  Future<List<PrototypeStation>> fetchStations({
    double? lat,
    double? lng,
    bool sunvineOnly = false,
  }) async {
    final params = <String>[];
    if (lat != null && lng != null) {
      params.add('lat=$lat');
      params.add('lng=$lng');
    }
    if (sunvineOnly) {
      params.add('sunvineOnly=true');
    }
    final query = params.isEmpty ? '' : '?${params.join('&')}';
    final res = await _api.getJson('/v1/stations$query');
    final list = res['stations'] as List<dynamic>? ?? const [];
    return list.whereType<Map<String, dynamic>>().map(_mapStation).toList();
  }

  PrototypeStation _mapStation(Map<String, dynamic> json) {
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

    return PrototypeStation(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Sunvine Station',
      address: json['address']?.toString() ?? '',
      fullAddress: '${json['address'] ?? ''}, ${json['city'] ?? ''}',
      distanceKm: distLabel,
      connectors: connectors
          .map((c) => c['connectorType']?.toString() ?? 'CCS2')
          .toSet()
          .toList(),
      status: freeCount > 0 ? StationStatus.available : StationStatus.offline,
      freePorts: freeCount,
      totalPorts: connectors.length,
      maxKw: maxKw,
      pricePerKwh: '₹18.00/kWh',
      etaMinutes: 10,
      open247: true,
      isSunvineOwned: json['is_sunvine_owned'] == true,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      chargers: connectors
          .map(
            (c) => PrototypeCharger(
              name: 'Gun #${c['connectorIndex'] ?? 1}',
              type: 'DC',
              powerKw: '${c['maxKw'] ?? 60}kW',
              pricePerKwh: '₹18.00/kWh',
              connectorType: c['connectorType']?.toString() ?? 'CCS2',
              lastUsed: c['chargerOnline'] == true ? 'Online' : 'Offline',
              compatible: true,
            ),
          )
          .toList(),
    );
  }
}
