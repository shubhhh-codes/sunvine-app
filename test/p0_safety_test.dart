import 'package:flutter_test/flutter_test.dart';
import 'package:sunvine_ev/app/config/api_config.dart';
import 'package:sunvine_ev/features/charging/data/charging_repository.dart';
import 'package:sunvine_ev/features/history/data/receipt_formatter.dart';

void main() {
  test('ApiConfig enforces https for non-local production URLs', () {
    expect(
      () => ApiConfig.parse('http://api.sunvine.in', requireHttps: true),
      throwsArgumentError,
    );
    expect(
      ApiConfig.parse(
        'https://api.sunvine.in',
        requireHttps: true,
      ).baseUrl.scheme,
      'https',
    );
    expect(
      ApiConfig.parse('http://127.0.0.1:3000', requireHttps: true).baseUrl.host,
      '127.0.0.1',
    );
  });

  test('ResolvedConnector rejects responses missing authoritative tariff', () {
    expect(
      () => ResolvedConnector.fromJson({
        'connector_id': 'c-1',
        'connector_index': 1,
      }),
      throwsFormatException,
    );
  });

  test('ReceiptFormatter handles short sessionId without RangeError', () {
    const receipt = SessionReceiptModel(
      sessionId: 'abc',
      receiptNumber: null,
      sacCode: '998714',
      status: 'COMPLETED',
      stopReason: 'USER_STOP',
      stationName: 'Sunvine Hub',
      ocppIdentity: 'SV-TEST-01',
      connectorType: 'CCS2',
      maxKw: 60,
      heldPaise: 10000,
      ratePaisePerKwh: 1800,
      consumedWh: 1000,
      energyPaise: 1800,
      cgstPaise: 162,
      sgstPaise: 162,
      gstPaise: 324,
      totalPaise: 2124,
    );
    expect(ReceiptFormatter.toHtml(receipt), contains('Receipt # abc'));
  });
}
