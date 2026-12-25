import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/network/sunvine_api_client.dart';
import '../../../shared/widgets/sunvine_widgets.dart';
import '../../history/presentation/live_session_screen.dart';
import '../data/charging_repository.dart';

export 'qr_manual_entry_sheet.dart';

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
    builder: (ctx) => _QrDetectedContent(
      rawCode: rawCode,
      connector: connector,
      initialError: errorMsg,
      repo: repo,
      parentContext: context,
    ),
  );
}

class _QrDetectedContent extends StatefulWidget {
  const _QrDetectedContent({
    required this.rawCode,
    required this.connector,
    required this.initialError,
    required this.repo,
    required this.parentContext,
  });

  final String rawCode;
  final ResolvedConnector? connector;
  final String? initialError;
  final ChargingRepository repo;
  final BuildContext parentContext;

  @override
  State<_QrDetectedContent> createState() => _QrDetectedContentState();
}

class _QrDetectedContentState extends State<_QrDetectedContent> {
  bool _starting = false;
  bool _uncertainStart = false;
  String? _pendingKey;
  String? _actionError;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    final connector = widget.connector;
    final canStart =
        connector != null &&
        connector.isOnline &&
        connector.status == 'Available' &&
        !_starting &&
        !_uncertainStart;

    final buttonLabel = _starting
        ? 'Starting...'
        : _uncertainStart
        ? 'Check Sessions Before Retry'
        : connector == null
        ? 'Unavailable'
        : !connector.isOnline
        ? 'Charger Offline'
        : connector.status != 'Available'
        ? 'Connector ${connector.status}'
        : 'Start Charging';

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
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
                      Text(
                        'Charger QR Detected',
                        style: TextStyle(
                          color: p.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Code: ${widget.rawCode}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: p.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (widget.initialError != null || connector == null)
              Text(
                widget.initialError ?? 'Could not resolve charger QR.',
                style: const TextStyle(color: SunvineColors.error),
              )
            else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.surfaceMuted,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      connector.stationName,
                      style: TextStyle(
                        color: p.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${connector.ocppIdentity} • Gun #${connector.connectorIndex} (${connector.connectorType}, ${connector.maxKw}kW)',
                      style: TextStyle(color: p.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Status: ${connector.isOnline ? connector.status : "Offline"} • ₹${(connector.ratePaisePerKwh / 100).toStringAsFixed(2)}/kWh + GST',
                      style: TextStyle(
                        color: p.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (_actionError != null) ...[
                const SizedBox(height: 10),
                Text(
                  _actionError!,
                  style: const TextStyle(
                    color: SunvineColors.error,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: p.chipSelectedBg,
                    foregroundColor: p.chipSelectedFg,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: canStart
                      ? () async {
                          setState(() {
                            _starting = true;
                            _actionError = null;
                          });
                          try {
                            _pendingKey ??= widget.repo.newIdempotencyKey(
                              'start',
                            );
                            final session = await widget.repo.startSession(
                              connector.connectorId,
                              idempotencyKey: _pendingKey,
                            );
                            if (!context.mounted) return;
                            Navigator.of(context).pop();
                            if (!widget.parentContext.mounted) return;
                            Navigator.of(widget.parentContext).pushReplacement(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    LiveSessionScreen(sessionId: session.id),
                              ),
                            );
                          } on SunvineApiException catch (err) {
                            if (!mounted) return;
                            final uncertain =
                                err.statusCode == 0 ||
                                err.code == 'REQUEST_TIMEOUT' ||
                                err.code == 'START_DISPATCH_UNCERTAIN';
                            setState(() {
                              _starting = false;
                              _uncertainStart = uncertain;
                              _actionError = uncertain
                                  ? 'Start confirmation timed out. Open Sessions to verify before retrying.'
                                  : err.message;
                            });
                          }
                        }
                      : null,
                  child: Text(
                    buttonLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
