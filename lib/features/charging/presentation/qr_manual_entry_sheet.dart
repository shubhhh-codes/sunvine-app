import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../shared/widgets/sunvine_widgets.dart';

Future<void> showQrManualEntrySheet(
  BuildContext context,
  ValueChanged<String> onSubmitCode,
) {
  final textController = TextEditingController();
  return showSunvineSheet<void>(
    context: context,
    builder: (ctx) {
      final p = SunvinePalette.of(ctx);
      return Padding(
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
            Text(
              'Enter Charger Code',
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Type the QR code or pick the live simulator connector.',
              style: TextStyle(color: p.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: textController,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                hintText: 'e.g. SUNVINE-SIM-001-C1',
                filled: true,
                fillColor: p.surfaceMuted,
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
                  backgroundColor: p.chipSelectedBg,
                  foregroundColor: p.chipSelectedFg,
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
      );
    },
  );
}
