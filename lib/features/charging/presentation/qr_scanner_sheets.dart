import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../discovery/data/prototype_stations.dart';
import '../../discovery/presentation/screens/station_detail_screen.dart';

PrototypeStation matchStationFromCode(String code) {
  final normalized = code.toLowerCase();
  if (normalized.contains('race') || normalized.contains('sv-2')) {
    return prototypeStations[1];
  }
  return prototypeStations.first;
}

Future<void> showQrDetectedSheet(BuildContext context, String rawCode) async {
  final station = matchStationFromCode(rawCode);
  await showModalBottomSheet<void>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(SunvineRadii.sheet),
      ),
    ),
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
                  station.name,
                  style: const TextStyle(
                    color: SunvineColors.navy,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${station.chargers.first.name} • ${station.chargers.first.powerKw} • ${station.chargers.first.pricePerKwh}',
                  style: const TextStyle(
                    color: SunvineColors.textBody,
                    fontSize: 13,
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
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => StationDetailScreen(station: station),
                  ),
                );
              },
              child: const Text(
                'Open Charger & View Tariff',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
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
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(SunvineRadii.sheet),
      ),
    ),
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
            'Type the ID printed below the QR sticker or pick a demo charger.',
            style: TextStyle(color: SunvineColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: textController,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: 'e.g. SV-KALAWAD-01',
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
                label: const Text('Demo: SV-KALAWAD-01'),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  onSubmitCode('SV-KALAWAD-01');
                },
              ),
              ActionChip(
                label: const Text('Demo: SV-RACE-60'),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  onSubmitCode('SV-RACE-60');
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
