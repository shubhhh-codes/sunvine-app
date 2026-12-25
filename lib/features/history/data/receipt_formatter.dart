import '../../charging/data/charging_repository.dart';

class ReceiptFormatter {
  static String _rs(int paise) => '₹${(paise / 100).toStringAsFixed(2)}';

  static String _esc(String raw) => raw
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');

  static String toPlainText(SessionReceiptModel r) {
    return [
      'Sunvine EV — GST Tax Invoice',
      if (r.receiptNumber != null) 'Receipt: ${r.receiptNumber}',
      'Station: ${r.stationName} (${r.ocppIdentity})',
      'Connector: ${r.connectorType}, ${r.maxKw}kW',
      'Status: ${r.status}',
      'Energy Delivered: ${(r.consumedWh / 1000).toStringAsFixed(3)} kWh',
      'Rate: ${_rs(r.ratePaisePerKwh)}/kWh',
      'Energy Charges: ${_rs(r.energyPaise)}',
      'CGST (9%): ${_rs(r.cgstPaise)}',
      'SGST (9%): ${_rs(r.sgstPaise)}',
      'Total Paid: ${_rs(r.totalPaise)}',
      'Session ID: ${r.sessionId}',
    ].join('\n');
  }

  static String toHtml(SessionReceiptModel r) {
    final station = _esc('${r.stationName} (${r.ocppIdentity})');
    final fallbackId = r.sessionId.length > 8
        ? r.sessionId.substring(0, 8)
        : r.sessionId;
    final receiptNo = _esc(r.receiptNumber ?? fallbackId);
    return '''
<!doctype html>
<html>
<head>
<meta charset="utf-8"/>
<style>
  body { font-family: sans-serif; color: #111827; padding: 24px; max-width: 560px; margin: 0 auto; }
  h1 { font-size: 20px; margin: 0 0 4px; color: #0b1220; }
  .sub { color: #6b7280; font-size: 13px; margin-bottom: 18px; }
  table { width: 100%; border-collapse: collapse; margin-top: 12px; }
  td { padding: 8px 0; border-bottom: 1px solid #e5e7eb; font-size: 14px; }
  td:last-child { text-align: right; font-weight: 600; }
  .total td { font-size: 16px; font-weight: 700; border-top: 2px solid #0b1220; border-bottom: none; padding-top: 12px; }
  .foot { margin-top: 24px; font-size: 12px; color: #6b7280; }
</style>
</head>
<body>
  <h1>Sunvine EV — GST Tax Invoice</h1>
  <div class="sub">Receipt # $receiptNo &bull; $station</div>
  <table>
    <tr><td>Connector</td><td>${_esc(r.connectorType)} (${r.maxKw}kW)</td></tr>
    <tr><td>Session Status</td><td>${_esc(r.status)}</td></tr>
    <tr><td>Energy Delivered</td><td>${(r.consumedWh / 1000).toStringAsFixed(3)} kWh</td></tr>
    <tr><td>Tariff Rate</td><td>${_rs(r.ratePaisePerKwh)}/kWh</td></tr>
    <tr><td>Energy Subtotal</td><td>${_rs(r.energyPaise)}</td></tr>
    <tr><td>CGST (9%)</td><td>${_rs(r.cgstPaise)}</td></tr>
    <tr><td>SGST (9%)</td><td>${_rs(r.sgstPaise)}</td></tr>
    <tr class="total"><td>Total Paid</td><td>${_rs(r.totalPaise)}</td></tr>
  </table>
  <div class="foot">SAC ${_esc(r.sacCode)} &bull; Session ID: ${_esc(r.sessionId)}<br/>Thank you for charging with Sunvine EV.</div>
</body>
</html>
''';
  }
}
