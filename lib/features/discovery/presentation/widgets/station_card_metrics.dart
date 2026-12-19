import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../data/prototype_stations.dart';

class StationCardMetricsRow extends StatelessWidget {
  const StationCardMetricsRow({
    required this.station,
    this.showEta = true,
    super.key,
  });

  final PrototypeStation station;
  final bool showEta;

  @override
  Widget build(BuildContext context) {
    final palette = SunvinePalette.of(context);
    final portColor = switch (station.status) {
      StationStatus.available => SunvineColors.success,
      StationStatus.busy => const Color(0xFFF97316),
      StationStatus.offline => palette.textSecondary,
    };
    final dot = Text(
      '•',
      style: TextStyle(color: palette.textSecondary, fontSize: 12),
    );
    return Wrap(
      spacing: 7,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          station.pricePerKwh,
          style: TextStyle(
            color: palette.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        dot,
        Text(
          '${station.maxKw} kW',
          style: TextStyle(
            color: palette.textPrimary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        dot,
        Text(
          '${station.freePorts}/${station.totalPorts} free',
          style: TextStyle(
            color: portColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (showEta) ...[
          dot,
          Text(
            '${station.etaMinutes} min',
            style: TextStyle(
              color: palette.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

class StationConnectorChip extends StatelessWidget {
  const StationConnectorChip({
    required this.type,
    required this.powerKw,
    super.key,
  });

  final String type;
  final String powerKw;

  @override
  Widget build(BuildContext context) {
    final palette = SunvinePalette.of(context);
    final isDc = type == 'DC';
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDc ? SunvineColors.navy : palette.surfaceMuted,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isDc ? Icons.bolt_rounded : Icons.electrical_services_rounded,
            size: 15,
            color: isDc ? SunvineColors.primary : palette.textPrimary,
          ),
          const SizedBox(width: 4),
          Text(
            '$type $powerKw',
            style: TextStyle(
              color: isDc ? Colors.white : palette.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class StationCardActions extends StatelessWidget {
  const StationCardActions({
    required this.canStart,
    required this.onStart,
    this.onNavigate,
    super.key,
  });

  final bool canStart;
  final VoidCallback onStart;
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final palette = SunvinePalette.of(context);
    return Row(
      children: [
        if (onNavigate != null) ...[
          Expanded(
            child: SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: onNavigate,
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.textPrimary,
                  side: BorderSide(color: palette.border, width: 1.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: const Icon(Icons.navigation_rounded, size: 17),
                label: const Text(
                  'Navigate',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: canStart ? onStart : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: SunvineColors.primary,
                foregroundColor: SunvineColors.navy,
                disabledBackgroundColor: palette.surfaceMuted,
                disabledForegroundColor: palette.textSecondary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              icon: const Icon(Icons.bolt_rounded, size: 18),
              label: const Text(
                'Start',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
