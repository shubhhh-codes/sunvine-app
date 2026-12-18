import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../shared/widgets/sunvine_widgets.dart';
import '../../data/prototype_stations.dart';

class StationCard extends StatelessWidget {
  const StationCard({
    required this.station,
    required this.onTap,
    this.onNavigate,
    super.key,
  });

  final PrototypeStation station;
  final VoidCallback onTap;
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SunvineColors.canvas,
      borderRadius: BorderRadius.circular(SunvineRadii.card),
      elevation: 3,
      shadowColor: const Color(0x140D1B3E),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SunvineRadii.card),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SunvineRadii.card),
            border: Border.all(color: SunvineColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: station.isSunvineOwned
                                ? SunvineColors.navy
                                : SunvineColors.success,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            station.isSunvineOwned
                                ? Icons.bolt_rounded
                                : Icons.ev_station_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                station.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: SunvineColors.navy,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                station.address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: SunvineColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          station.distanceKm,
                          style: const TextStyle(
                            color: SunvineColors.navy,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        for (final tag in station.connectors) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: SunvineColors.subtle,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: SunvineColors.border),
                            ),
                            child: Text(
                              tag,
                              style: const TextStyle(
                                color: SunvineColors.navy,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        const Spacer(),
                        StatusBadge(
                          label: station.available ? 'Available' : 'Busy',
                          isSuccess: station.available,
                          icon: Icons.check_circle_rounded,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (station.open247 || onNavigate != null)
                Container(
                  width: double.infinity,
                  color: SunvineColors.subtle,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  child: Row(
                    children: [
                      if (station.open247) ...[
                        const Icon(
                          Icons.hourglass_bottom_rounded,
                          size: 14,
                          color: SunvineColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Open 24/7',
                          style: TextStyle(
                            color: SunvineColors.navy,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      const Spacer(),
                      if (onNavigate != null)
                        Material(
                          color: SunvineColors.navy,
                          borderRadius: BorderRadius.circular(8),
                          child: InkWell(
                            onTap: onNavigate,
                            borderRadius: BorderRadius.circular(8),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.navigation_rounded,
                                    size: 13,
                                    color: SunvineColors.primary,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Navigate',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
