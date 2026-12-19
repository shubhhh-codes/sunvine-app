import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../data/prototype_stations.dart';
import 'station_card_metrics.dart';

class StationRowCompact extends StatelessWidget {
  const StationRowCompact({
    required this.station,
    required this.onTap,
    this.selected = false,
    this.showEta = false,
    super.key,
  });

  final PrototypeStation station;
  final VoidCallback onTap;
  final bool selected;
  final bool showEta;

  @override
  Widget build(BuildContext context) {
    return _StationSurface(
      selected: selected,
      onTap: onTap,
      child: _StationCoreContent(station: station, showEta: showEta),
    );
  }
}

class StationCardFull extends StatelessWidget {
  const StationCardFull({
    required this.station,
    required this.onTap,
    this.onNavigate,
    this.onStart,
    this.selected = true,
    super.key,
  });

  final PrototypeStation station;
  final VoidCallback onTap;
  final VoidCallback? onNavigate;
  final VoidCallback? onStart;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return _StationSurface(
      selected: selected,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StationCoreContent(station: station, showEta: true),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final charger in station.chargers)
                StationConnectorChip(
                  type: charger.type,
                  powerKw: charger.powerKw,
                ),
            ],
          ),
          const SizedBox(height: 12),
          StationCardActions(
            canStart: station.status != StationStatus.offline,
            onNavigate: onNavigate,
            onStart: onStart ?? onTap,
          ),
        ],
      ),
    );
  }
}

/// Alias kept for existing list usages.
typedef StationCard = StationCardFull;

class _StationSurface extends StatelessWidget {
  const _StationSurface({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFFAFDF0) : SunvineColors.muted,
      elevation: selected ? 2 : 0,
      shadowColor: const Color(0x18B0CB1F),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SunvineRadii.card),
        side: selected
            ? const BorderSide(color: SunvineColors.primary, width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SunvineRadii.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: child,
        ),
      ),
    );
  }
}

class _StationCoreContent extends StatelessWidget {
  const _StationCoreContent({required this.station, required this.showEta});

  final PrototypeStation station;
  final bool showEta;

  @override
  Widget build(BuildContext context) {
    final (statusColor, statusLabel) = switch (station.status) {
      StationStatus.available => (SunvineColors.success, 'Available'),
      StationStatus.busy => (const Color(0xFFF97316), 'Busy'),
      StationStatus.offline => (SunvineColors.textSecondary, 'Offline'),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: station.isSunvineOwned
                ? SunvineColors.navy
                : SunvineColors.border,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            station.isSunvineOwned
                ? Icons.bolt_rounded
                : Icons.ev_station_rounded,
            color: station.isSunvineOwned
                ? SunvineColors.primary
                : SunvineColors.navy,
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      station.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: SunvineColors.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        statusLabel,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${station.distanceKm} • ${station.address}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: SunvineColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              StationCardMetricsRow(station: station, showEta: showEta),
            ],
          ),
        ),
      ],
    );
  }
}
