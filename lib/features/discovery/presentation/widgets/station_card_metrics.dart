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
    final portColor = switch (station.status) {
      StationStatus.available => SunvineColors.success,
      StationStatus.busy => const Color(0xFFC2410C),
      StationStatus.offline => SunvineColors.textSecondary,
    };
    const dot = Text(
      '•',
      style: TextStyle(color: SunvineColors.textMuted, fontSize: 12),
    );
    return Wrap(
      spacing: 7,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          station.pricePerKwh,
          style: const TextStyle(
            color: SunvineColors.navy,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        dot,
        Text(
          '${station.maxKw} kW',
          style: const TextStyle(
            color: SunvineColors.navy,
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
            style: const TextStyle(
              color: SunvineColors.textSecondary,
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
    final isDc = type == 'DC';
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDc ? SunvineColors.navy : SunvineColors.muted,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isDc ? Icons.bolt_rounded : Icons.electrical_services_rounded,
            size: 15,
            color: isDc ? SunvineColors.primary : SunvineColors.navy,
          ),
          const SizedBox(width: 4),
          Text(
            '$type $powerKw',
            style: TextStyle(
              color: isDc ? Colors.white : SunvineColors.navy,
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
    return Row(
      children: [
        if (onNavigate != null) ...[
          Expanded(
            child: SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: onNavigate,
                style: OutlinedButton.styleFrom(
                  foregroundColor: SunvineColors.navy,
                  side: const BorderSide(color: SunvineColors.navy, width: 1.3),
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
                disabledBackgroundColor: SunvineColors.subtle,
                disabledForegroundColor: SunvineColors.textSecondary,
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
