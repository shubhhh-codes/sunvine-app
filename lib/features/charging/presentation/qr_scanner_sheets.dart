import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/network/sunvine_api_client.dart';
import '../../../shared/widgets/sunvine_widgets.dart';
import '../../history/presentation/live_session_screen.dart';
import '../data/charging_repository.dart';

Future<void> showQrDetectedSheet(BuildContext context, String rawCode) async {
  final repo = ChargingRepository();
  ResolvedConnector? connector;
  String? errorMsg;
  try {
    connector = await repo.resolveConnector(rawCode);
  } on SunvineApiException catch (err) {
    errorMsg = err.message;
  }

  if (!context.mounted) return;

  await showSunvineSheet<void>(
    context: context,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: SunvineColors.navy,
                child: Icon(
                  Icons.qr_code_2_rounded,
                  color: SunvineColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Charger QR Detected',
                      style: TextStyle(
                        color: SunvineColors.navy,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Code: $rawCode',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: SunvineColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (errorMsg != null || connector == null)
            Text(
              errorMsg ?? 'Could not resolve charger QR.',
              style: const TextStyle(color: Colors.redAccent),
            )
          else ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: SunvineColors.warmCream,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    connector.stationName,
                    style: const TextStyle(
                      color: SunvineColors.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${connector.ocppIdentity} • Gun #${connector.connectorIndex} (${connector.connectorType}, ${connector.maxKw}kW)',
                    style: const TextStyle(
                      color: SunvineColors.textBody,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Status: ${connector.isOnline ? connector.status : "Offline"} • ₹${(connector.ratePaisePerKwh / 100).toStringAsFixed(2)}/kWh + GST',
                    style: const TextStyle(
                      color: SunvineColors.navy,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: SunvineColors.navy,
                  foregroundColor: SunvineColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(SunvineRadii.button),
                  ),
                ),
                onPressed: connector.isOnline
                    ? () async {
                        try {
                          final session = await repo.startSession(
                            connector!.connectorId,
                          );
                          if (!ctx.mounted) return;
                          Navigator.of(ctx).pop();
                          if (!context.mounted) return;
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  LiveSessionScreen(sessionId: session.id),
                            ),
                          );
                        } on SunvineApiException catch (err) {
                          if (!ctx.mounted) return;
                          ScaffoldMessenger.of(
                            ctx,
                          ).showSnackBar(SnackBar(content: Text(err.message)));
                        }
                      }
                    : null,
                child: const Text(
                  'Start Charging',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

void showQrManualEntrySheet(
  BuildContext context,
  ValueChanged<String> onSubmitCode,
) {
  final textController = TextEditingController();
  showSunvineSheet<void>(
    context: context,
    builder: (ctx) => Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        MediaQuery.of(ctx).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Enter Charger Code',
            style: TextStyle(
              color: SunvineColors.navy,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Type the QR code or pick the live simulator connector.',
            style: TextStyle(color: SunvineColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: textController,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: 'e.g. SUNVINE-SIM-001-C1',
              filled: true,
              fillColor: SunvineColors.subtle,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              ActionChip(
                label: const Text('Sim Gun 1: SUNVINE-SIM-001-C1'),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  onSubmitCode('SUNVINE-SIM-001-C1');
                },
              ),
              ActionChip(
                label: const Text('Sim Gun 2: SUNVINE-SIM-001-C2'),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  onSubmitCode('SUNVINE-SIM-001-C2');
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: SunvineColors.navy,
                foregroundColor: SunvineColors.primary,
              ),
              onPressed: () {
                final val = textController.text.trim();
                if (val.isEmpty) return;
                Navigator.of(ctx).pop();
                onSubmitCode(val);
              },
              child: const Text('Continue'),
            ),
          ),
        ],
      ),
    ),
  );
}
