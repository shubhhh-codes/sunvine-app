import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/platform/sunvine_platform_bridge.dart';
import '../../charging/data/charging_repository.dart';
import '../data/receipt_formatter.dart';

class LiveSessionHeroRing extends StatelessWidget {
  const LiveSessionHeroRing({
    required this.receipt,
    required this.subtitle,
    super.key,
  });

  final SessionReceiptModel receipt;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    final kwh = receipt.consumedWh / 1000;
    final progress = receipt.status == 'COMPLETED'
        ? 1.0
        : (kwh / 20.0).clamp(0.12, 0.95);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      receipt.stationName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${receipt.ocppIdentity} • ${receipt.connectorType} (${receipt.maxKw}kW)',
                      style: TextStyle(color: p.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: receipt.isActiveLike
                      ? SunvineColors.selectedGreenBg
                      : p.surfaceMuted,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  receipt.status,
                  style: TextStyle(
                    color: receipt.isActiveLike
                        ? SunvineColors.navy
                        : p.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 164,
            height: 164,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 164,
                  height: 164,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 10,
                    backgroundColor: p.surfaceMuted,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      SunvineColors.primary,
                    ),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${kwh.toStringAsFixed(2)} kWh',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '₹${(receipt.totalPaise / 100).toStringAsFixed(2)}',
                      style: TextStyle(
                        color: p.isDark
                            ? SunvineColors.primary
                            : SunvineColors.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color:
                  receipt.stopReason == 'INSUFFICIENT_FUNDS_AUTO_STOP' ||
                      receipt.status == 'PROVISIONAL_REVIEW'
                  ? Colors.deepOrange
                  : p.textSecondary,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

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
          child: SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                shape: const StadiumBorder(),
                side: BorderSide(color: SunvinePalette.of(context).border),
              ),
              onPressed: () => SunvinePlatformBridge.shareText(
                'Sunvine EV Receipt',
                ReceiptFormatter.toPlainText(receipt),
              ),
              icon: const Icon(Icons.share_outlined, size: 18),
              label: const Text(
                'Share Receipt',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: SunvinePalette.of(context).chipSelectedBg,
                foregroundColor: SunvinePalette.of(context).chipSelectedFg,
                elevation: 0,
                shape: const StadiumBorder(),
              ),
              onPressed: () => SunvinePlatformBridge.printHtml(
                'Sunvine_${receipt.receiptNumber ?? receipt.sessionId}',
                ReceiptFormatter.toHtml(receipt),
              ),
              icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
              label: const Text(
                'Save PDF',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SessionMetricCard extends StatelessWidget {
  const SessionMetricCard({
    required this.label,
    required this.value,
    super.key,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: p.textSecondary, fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: p.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class ProvisionalReviewBanner extends StatelessWidget {
  const ProvisionalReviewBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x1FD97706),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD97706)),
      ),
      child: Text(
        'Final meter reading could not be confirmed automatically. This session is under Finance review before final settlement.',
        style: TextStyle(
          color: SunvinePalette.of(context).textPrimary,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
