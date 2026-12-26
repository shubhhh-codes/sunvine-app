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
    if (!station.isSunvineOwned) {
      return Text(
        'Public Station • Directions Only',
        style: TextStyle(
          color: palette.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      );
    }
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

class StationConnectorChipsWrap extends StatelessWidget {
  const StationConnectorChipsWrap({required this.chargers, super.key});

  final List<PrototypeCharger> chargers;

  @override
  Widget build(BuildContext context) {
    final grouped = <(String, String), int>{};
    for (final c in chargers) {
      final key = (c.type, c.powerKw);
      grouped[key] = (grouped[key] ?? 0) + 1;
    }
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        for (final entry in grouped.entries)
          StationConnectorChip(
            type: entry.key.$1,
            powerKw: entry.key.$2,
            count: entry.value,
          ),
      ],
    );
  }
}

class StationConnectorChip extends StatelessWidget {
  const StationConnectorChip({
    required this.type,
    required this.powerKw,
    this.count = 1,
    super.key,
  });

  final String type;
  final String powerKw;
  final int count;

  @override
  Widget build(BuildContext context) {
    final palette = SunvinePalette.of(context);
    final isDc = type == 'DC';
    final label = count > 1 ? '$type $powerKw × $count' : '$type $powerKw';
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
            label,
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
    final primaryBg = palette.isDark
        ? SunvineColors.primary
        : SunvineColors.navy;
    final primaryFg = palette.isDark ? SunvineColors.navy : Colors.white;
    final primaryIconColor = palette.isDark
        ? SunvineColors.navy
        : SunvineColors.primary;

    if (!canStart) {
      if (onNavigate == null) return const SizedBox.shrink();
      return SizedBox(
        width: double.infinity,
        height: 46,
        child: ElevatedButton.icon(
          onPressed: onNavigate,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryBg,
            foregroundColor: primaryFg,
            elevation: 0,
            shape: const StadiumBorder(),
          ),
          icon: Icon(Icons.directions_rounded, size: 18, color: primaryFg),
          label: const Text(
            'Directions',
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
        ),
      );
    }

    return Row(
      children: [
        if (onNavigate != null) ...[
          Expanded(
            child: SizedBox(
              height: 46,
              child: OutlinedButton.icon(
                onPressed: onNavigate,
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.textPrimary,
                  side: BorderSide(color: palette.border, width: 1.3),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: const Icon(Icons.directions_rounded, size: 17),
                label: const Text(
                  'Directions',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: SizedBox(
            height: 46,
            child: ElevatedButton.icon(
              onPressed: onStart,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBg,
                foregroundColor: primaryFg,
                elevation: 0,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              icon: Icon(Icons.bolt_rounded, size: 18, color: primaryIconColor),
              label: const Text(
                'Start Charging',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
