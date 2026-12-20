import 'package:flutter_test/flutter_test.dart';

import 'package:sunvine_ev/app/config/api_config.dart';
import 'package:sunvine_ev/features/auth/data/auth_repository.dart';
import 'package:sunvine_ev/features/charging/data/charging_repository.dart';

void main() {
  test('ApiConfig accepts valid http and https URLs', () {
    expect(
      ApiConfig.parse('http://127.0.0.1:3000').baseUrl.toString(),
      'http://127.0.0.1:3000',
    );
    expect(
      ApiConfig.parse('https://api.sunvine.in').baseUrl.toString(),
      'https://api.sunvine.in',
    );
  });

  test('ApiConfig rejects empty or non-http URLs', () {
    expect(() => ApiConfig.parse(''), throwsArgumentError);
    expect(() => ApiConfig.parse('ftp://example.com'), throwsArgumentError);
  });

  test('AuthRepository normalizes 10-digit Indian phone numbers', () {
    expect(AuthRepository.normalizeIndianPhone('9876543210'), '+919876543210');
    expect(
      AuthRepository.normalizeIndianPhone('+919876543210'),
      '+919876543210',
    );
  });

  test(
    'SessionReceiptModel parses CGST/SGST and sequential receipt number',
    () {
      final model = SessionReceiptModel.fromJson({
        'sessionId': 'sess-1',
        'receiptNumber': 'SV-2026-000001',
        'sacCode': '998714',
        'status': 'COMPLETED',
        'stopReason': 'INSUFFICIENT_FUNDS_AUTO_STOP',
        'stationName': 'Sunvine Hub',
        'ocppIdentity': 'SUNVINE-SIM-001',
        'connectorType': 'CCS2',
        'maxKw': 60,
        'heldPaise': 10000,
        'ratePaisePerKwh': 1800,
        'consumedWh': 5000,
        'energyPaise': 9000,
        'cgstPaise': 810,
        'sgstPaise': 810,
        'gstPaise': 1620,
        'totalPaise': 10620,
      });
      expect(model.receiptNumber, 'SV-2026-000001');
      expect(model.cgstPaise + model.sgstPaise, model.gstPaise);
      expect(model.isActiveLike, isFalse);
    },
  );
}
