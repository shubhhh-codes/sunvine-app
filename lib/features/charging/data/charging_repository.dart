import 'dart:math';

import '../../../core/network/sunvine_api_client.dart';

class ResolvedConnector {
  const ResolvedConnector({
    required this.connectorId,
    required this.connectorIndex,
    required this.connectorType,
    required this.maxKw,
    required this.status,
    required this.ocppIdentity,
    required this.isOnline,
    required this.stationName,
    required this.isSunvineOwned,
    required this.ratePaisePerKwh,
    required this.gstBps,
    required this.minBalancePaise,
  });

  final String connectorId;
  final int connectorIndex;
  final String connectorType;
  final int maxKw;
  final String status;
  final String ocppIdentity;
  final bool isOnline;
  final String stationName;
  final bool isSunvineOwned;
  final int ratePaisePerKwh;
  final int gstBps;
  final int minBalancePaise;

  factory ResolvedConnector.fromJson(Map<String, dynamic> json) {
    return ResolvedConnector(
      connectorId: json['connector_id']?.toString() ?? '',
      connectorIndex: (json['connector_index'] as num?)?.toInt() ?? 1,
      connectorType: json['connector_type']?.toString() ?? 'CCS2',
      maxKw: (json['max_kw'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? 'Unknown',
      ocppIdentity: json['ocpp_identity']?.toString() ?? '',
      isOnline: json['is_online'] == true,
      stationName: json['station_name']?.toString() ?? 'Sunvine Station',
      isSunvineOwned: json['is_sunvine_owned'] == true,
      ratePaisePerKwh:
          (json['energy_rate_paise_per_kwh'] as num?)?.toInt() ?? 0,
      gstBps: (json['gst_bps'] as num?)?.toInt() ?? 1800,
      minBalancePaise: (json['min_balance_paise'] as num?)?.toInt() ?? 10000,
    );
  }
}

class ChargingSessionModel {
  const ChargingSessionModel({
    required this.id,
    required this.status,
    required this.stopReason,
    required this.heldPaise,
    required this.startWh,
    required this.lastWh,
    required this.stopWh,
    required this.finalTotalPaise,
    required this.createdAt,
  });

  final String id;
  final String status;
  final String? stopReason;
  final int heldPaise;
  final int? startWh;
  final int? lastWh;
  final int? stopWh;
  final int? finalTotalPaise;
  final String createdAt;

  bool get isActiveLike =>
      status == 'INITIATING' ||
      status == 'ACTIVE' ||
      status == 'STOPPING' ||
      status == 'UNCERTAIN_START';

  factory ChargingSessionModel.fromJson(Map<String, dynamic> json) {
    return ChargingSessionModel(
      id: json['id']?.toString() ?? '',
      status: json['status']?.toString() ?? 'UNKNOWN',
      stopReason: json['stop_reason']?.toString(),
      heldPaise: (json['held_paise'] as num?)?.toInt() ?? 0,
      startWh: (json['start_wh'] as num?)?.toInt(),
      lastWh: (json['last_wh'] as num?)?.toInt(),
      stopWh: (json['stop_wh'] as num?)?.toInt(),
      finalTotalPaise: (json['final_total_paise'] as num?)?.toInt(),
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}

class SessionReceiptModel {
  const SessionReceiptModel({
    required this.sessionId,
    required this.receiptNumber,
    required this.sacCode,
    required this.status,
    required this.stopReason,
    required this.stationName,
    required this.ocppIdentity,
    required this.connectorType,
    required this.maxKw,
    required this.heldPaise,
    required this.ratePaisePerKwh,
    required this.consumedWh,
    required this.energyPaise,
    required this.cgstPaise,
    required this.sgstPaise,
    required this.gstPaise,
    required this.totalPaise,
  });

  final String sessionId;
  final String? receiptNumber;
  final String sacCode;
  final String status;
  final String? stopReason;
  final String stationName;
  final String ocppIdentity;
  final String connectorType;
  final int maxKw;
  final int heldPaise;
  final int ratePaisePerKwh;
  final int consumedWh;
  final int energyPaise;
  final int cgstPaise;
  final int sgstPaise;
  final int gstPaise;
  final int totalPaise;

  bool get isActiveLike =>
      status == 'INITIATING' ||
      status == 'ACTIVE' ||
      status == 'STOPPING' ||
      status == 'UNCERTAIN_START';

  factory SessionReceiptModel.fromJson(Map<String, dynamic> json) {
    return SessionReceiptModel(
      sessionId: json['sessionId']?.toString() ?? '',
      receiptNumber: json['receiptNumber']?.toString(),
      sacCode: json['sacCode']?.toString() ?? '998714',
      status: json['status']?.toString() ?? 'UNKNOWN',
      stopReason: json['stopReason']?.toString(),
      stationName: json['stationName']?.toString() ?? 'Sunvine Station',
      ocppIdentity: json['ocppIdentity']?.toString() ?? '',
      connectorType: json['connectorType']?.toString() ?? 'CCS2',
      maxKw: (json['maxKw'] as num?)?.toInt() ?? 0,
      heldPaise: (json['heldPaise'] as num?)?.toInt() ?? 0,
      ratePaisePerKwh: (json['ratePaisePerKwh'] as num?)?.toInt() ?? 0,
      consumedWh: (json['consumedWh'] as num?)?.toInt() ?? 0,
      energyPaise: (json['energyPaise'] as num?)?.toInt() ?? 0,
      cgstPaise: (json['cgstPaise'] as num?)?.toInt() ?? 0,
      sgstPaise: (json['sgstPaise'] as num?)?.toInt() ?? 0,
      gstPaise: (json['gstPaise'] as num?)?.toInt() ?? 0,
      totalPaise: (json['totalPaise'] as num?)?.toInt() ?? 0,
    );
  }
}

class ChargingRepository {
  ChargingRepository({SunvineApiClient? apiClient})
    : _api = apiClient ?? SunvineApiClient();

  final SunvineApiClient _api;

  Future<ResolvedConnector> resolveConnector(String qrCode) async {
    final encoded = Uri.encodeQueryComponent(qrCode.trim());
    final res = await _api.getJson('/v1/connectors/resolve?qr=$encoded');
    final data = res['connector'] as Map<String, dynamic>?;
    if (data == null) {
      throw const SunvineApiException(
        code: 'NOT_FOUND',
        statusCode: 404,
        message: 'Connector not found.',
      );
    }
    return ResolvedConnector.fromJson(data);
  }

  Future<ChargingSessionModel> startSession(String connectorId) async {
    final rand = Random.secure().nextInt(999999);
    final key = 'app-${DateTime.now().millisecondsSinceEpoch}-$rand';
    final res = await _api.postJson('/v1/sessions/start', {
      'connectorId': connectorId,
      'idempotencyKey': key,
    });
    return ChargingSessionModel.fromJson(
      res['session'] as Map<String, dynamic>,
    );
  }

  Future<void> stopSession(String sessionId) async {
    await _api.postJson('/v1/sessions/$sessionId/stop', {});
  }

  Future<List<ChargingSessionModel>> getSessions() async {
    final res = await _api.getJson('/v1/sessions');
    final list = res['sessions'] as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ChargingSessionModel.fromJson)
        .toList();
  }

  Future<SessionReceiptModel> getSessionReceipt(String sessionId) async {
    final res = await _api.getJson('/v1/sessions/$sessionId/receipt');
    return SessionReceiptModel.fromJson(res['receipt'] as Map<String, dynamic>);
  }
}
