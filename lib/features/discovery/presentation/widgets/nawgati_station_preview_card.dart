import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/platform/sunvine_platform_bridge.dart';
import '../../data/prototype_stations.dart';
import 'station_brand_badge.dart';

class NawgatiStationPreviewCard extends StatelessWidget {
  const NawgatiStationPreviewCard({
    required this.station,
    required this.onTapCard,
    required this.onDirections,
    required this.onStartCharging,
    super.key,
  });

  final PrototypeStation station;
  final VoidCallback onTapCard;
  final VoidCallback onDirections;
  final VoidCallback onStartCharging;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    final isSunvine = station.isSunvineOwned;
    final ctaBg = p.isDark ? SunvineColors.primary : SunvineColors.navy;
    final ctaFg = p.isDark ? SunvineColors.navy : Colors.white;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(16, 32, 16, bottomPad + 14),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(SunvineRadii.sheet),
            ),
            border: Border(top: BorderSide(color: p.border)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x18000712),
                blurRadius: 14,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: onTapCard,
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            station.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => SunvinePlatformBridge.shareText(
                            station.name,
                            '${station.name}\n${station.fullAddress}\nhttps://www.google.com/maps/search/?api=1&query=${station.latitude},${station.longitude}',
                          ),
                          icon: Icon(
                            Icons.share_rounded,
                            size: 19,
                            color: p.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          Icons.directions_car_rounded,
                          size: 14,
                          color: p.textSecondary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          station.distanceKm,
                          style: TextStyle(
                            color: p.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (isSunvine) ...[
                          Text(
                            '  •  ${station.freePorts}/${station.totalPorts} free',
                            style: const TextStyle(
                              color: SunvineColors.success,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      station.fullAddress,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.textSecondary,
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isSunvine
                          ? '${station.status == StationStatus.available ? 'Available' : station.status.name} • ${station.pricePerKwh} • ${station.maxKw} kW'
                          : 'Public Station • Directions only',
                      style: TextStyle(
                        color: isSunvine
                            ? SunvineColors.success
                            : p.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (isSunvine && station.status != StationStatus.offline)
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: onStartCharging,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ctaBg,
                            foregroundColor: ctaFg,
                            elevation: 0,
                            shape: const StadiumBorder(),
                          ),
                          icon: Icon(
                            Icons.bolt_rounded,
                            size: 19,
                            color: p.isDark
                                ? SunvineColors.navy
                                : SunvineColors.primary,
                          ),
                          label: const Text(
                            'Start Charging',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: onDirections,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: p.textPrimary,
                          side: BorderSide(color: p.border, width: 1.3),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.directions_rounded, size: 18),
                        label: const Text(
                          'Navigate',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                )
              else
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: onDirections,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ctaBg,
                      foregroundColor: ctaFg,
                      elevation: 0,
                      shape: const StadiumBorder(),
                    ),
                    icon: const Icon(Icons.directions_rounded, size: 19),
                    label: const Text(
                      'Navigate',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Positioned(
          top: -24,
          left: 16,
          child: Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              color: p.surface,
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x18000712),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: StationBrandBadge(
              stationName: station.name,
              isSunvineOwned: isSunvine,
              logoUrl: station.logoUrl,
              size: 46,
              circular: true,
            ),
          ),
        ),
      ],
    );
  }
}
