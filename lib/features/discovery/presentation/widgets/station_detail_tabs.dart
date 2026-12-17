import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../shared/widgets/sunvine_widgets.dart';
import '../../data/prototype_stations.dart';

class StationChargerTab extends StatelessWidget {
  const StationChargerTab({required this.chargers, super.key});

  final List<PrototypeCharger> chargers;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: chargers.map((charger) {
          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: SunvineColors.canvas,
              borderRadius: BorderRadius.circular(SunvineRadii.card),
              border: Border.all(color: SunvineColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        charger.name,
                        style: const TextStyle(
                          color: SunvineColors.navy,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      charger.pricePerKwh,
                      style: const TextStyle(
                        color: SunvineColors.navy,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _TagBox(charger.type),
                    const SizedBox(width: 6),
                    _TagBox(charger.powerKw),
                    const Spacer(),
                    Text(
                      'Last used: ${charger.lastUsed}',
                      style: const TextStyle(
                        color: SunvineColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: SunvineColors.muted,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Column(
                        children: [
                          const Icon(
                            Icons.power_rounded,
                            size: 28,
                            color: SunvineColors.navy,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            charger.connectorType,
                            style: const TextStyle(
                              color: SunvineColors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Connector Gun 1',
                            style: TextStyle(
                              color: SunvineColors.navy,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          StatusBadge(
                            label: charger.compatible
                                ? 'Compatible'
                                : 'Not Compatible',
                            isSuccess: charger.compatible,
                            icon: charger.compatible
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class StationDetailsTab extends StatelessWidget {
  const StationDetailsTab({
    required this.fullAddress,
    required this.nearbyFilter,
    required this.onSelectNearby,
    super.key,
  });

  final String fullAddress;
  final int nearbyFilter;
  final ValueChanged<int> onSelectNearby;

  @override
  Widget build(BuildContext context) {
    const places = ['All', 'Restaurant', 'Mall', 'Cafe'];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Location Details',
            style: TextStyle(
              color: SunvineColors.navy,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            fullAddress,
            style: const TextStyle(
              color: SunvineColors.textSecondary,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Explore Nearby Places',
            style: TextStyle(
              color: SunvineColors.navy,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: List.generate(places.length, (i) {
              return FilterChipPill(
                label: places[i],
                selected: nearbyFilter == i,
                onTap: () => onSelectNearby(i),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class StationCircleIconButton extends StatelessWidget {
  const StationCircleIconButton({
    required this.icon,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: SunvineColors.navy, size: 20),
      ),
    );
  }
}

class StationMiniPill extends StatelessWidget {
  const StationMiniPill({required this.icon, required this.label, super.key});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: SunvineColors.subtle,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: SunvineColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: SunvineColors.navy),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: SunvineColors.navy,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _TagBox extends StatelessWidget {
  const _TagBox(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: SunvineColors.subtle,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: SunvineColors.border),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: SunvineColors.navy,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
