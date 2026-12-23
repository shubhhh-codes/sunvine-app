import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';

class RouteEndpointRow extends StatelessWidget {
  const RouteEndpointRow({
    required this.dotColor,
    required this.label,
    required this.city,
    super.key,
  });

  final Color dotColor;
  final String label;
  final String city;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(color: p.textSecondary, fontSize: 11.5),
            ),
            Text(
              city,
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class CorridorCard extends StatelessWidget {
  const CorridorCard({
    required this.route,
    required this.meta,
    required this.stopName,
    required this.chargerCount,
    required this.selected,
    required this.fromCity,
    required this.toCity,
    required this.onViewStops,
    super.key,
  });

  final String route;
  final String meta;
  final String stopName;
  final int chargerCount;
  final bool selected;
  final String fromCity;
  final String toCity;
  final VoidCallback? onViewStops;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: selected ? p.selectedCardBg : p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: selected ? SunvineColors.primary : p.border,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  route,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: SunvineColors.navy,
                  size: 20,
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(meta, style: TextStyle(color: p.textSecondary, fontSize: 12.5)),
          if (selected) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  fromCity,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: SunvineColors.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      stopName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: SunvineColors.navy,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  toCity,
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? SunvineColors.selectedGreenBg
                      : p.surfaceMuted,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$chargerCount Chargers along route',
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              if (selected)
                ElevatedButton(
                  onPressed: onViewStops,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: p.chipSelectedBg,
                    foregroundColor: p.chipSelectedFg,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                  ),
                  child: const Text(
                    'View Stops',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
