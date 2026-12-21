import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/platform/sunvine_platform_bridge.dart';
import '../../charging/data/charging_repository.dart';
import '../data/receipt_formatter.dart';

class LiveSessionMetricRow extends StatelessWidget {
  const LiveSessionMetricRow({
    required this.label,
    required this.value,
    this.bold = false,
    super.key,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: SunvinePalette.of(context).textPrimary,
      fontSize: bold ? 16 : 14,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

class ReceiptActionButtons extends StatelessWidget {
  const ReceiptActionButtons({required this.receipt, super.key});

  final SessionReceiptModel receipt;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => SunvinePlatformBridge.shareText(
              'Sunvine EV Receipt',
              ReceiptFormatter.toPlainText(receipt),
            ),
            icon: const Icon(Icons.share_outlined),
            label: const Text('Share Receipt'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: SunvinePalette.of(context).chipSelectedBg,
              foregroundColor: SunvinePalette.of(context).chipSelectedFg,
            ),
            onPressed: () => SunvinePlatformBridge.printHtml(
              'Sunvine_${receipt.receiptNumber ?? receipt.sessionId}',
              ReceiptFormatter.toHtml(receipt),
            ),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('Save PDF'),
          ),
        ),
      ],
    );
  }
}
