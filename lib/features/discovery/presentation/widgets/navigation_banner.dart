import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../data/prototype_stations.dart';
import '../../data/route_service.dart';

class NavigationTurnBanner extends StatelessWidget {
  const NavigationTurnBanner({
    required this.step,
    required this.distanceToTurnMeters,
    required this.arrived,
    required this.stationName,
    super.key,
  });

  final RouteStep? step;
  final int distanceToTurnMeters;
  final bool arrived;
  final String stationName;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top + 10;
    return Padding(
      padding: EdgeInsets.fromLTRB(14, topPad, 14, 0),
      child: Material(
        color: SunvineColors.navy,
        borderRadius: BorderRadius.circular(18),
        elevation: 6,
        shadowColor: const Color(0x40000712),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: arrived
                      ? SunvineColors.primary
                      : const Color(0xFF132038),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  arrived
                      ? Icons.flag_rounded
                      : _maneuverIcon(step?.maneuver ?? 'STRAIGHT'),
                  color: arrived ? SunvineColors.navy : SunvineColors.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      arrived
                          ? 'Arrived'
                          : _formatDistance(distanceToTurnMeters),
                      style: const TextStyle(
                        color: SunvineColors.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      arrived
                          ? stationName
                          : (step?.instruction ??
                                'Follow the highlighted route'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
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

  static IconData _maneuverIcon(String maneuver) {
    final m = maneuver.toUpperCase();
    if (m.contains('UTURN')) return Icons.u_turn_left_rounded;
    if (m.contains('ROUNDABOUT')) return Icons.roundabout_right_rounded;
    if (m.contains('SLIGHT_LEFT')) return Icons.turn_slight_left_rounded;
    if (m.contains('SLIGHT_RIGHT')) return Icons.turn_slight_right_rounded;
    if (m.contains('SHARP_LEFT')) return Icons.turn_sharp_left_rounded;
    if (m.contains('SHARP_RIGHT')) return Icons.turn_sharp_right_rounded;
    if (m.contains('LEFT')) return Icons.turn_left_rounded;
    if (m.contains('RIGHT')) return Icons.turn_right_rounded;
    if (m.contains('MERGE')) return Icons.merge_rounded;
    return Icons.straight_rounded;
  }

  static String _formatDistance(int meters) {
    if (meters >= 1000) {
      return '${(meters / 1000).toStringAsFixed(1)} km';
    }
    final rounded = ((meters / 10).round() * 10).clamp(10, 990);
    return '$rounded m';
  }
}

class NavigationBottomPanel extends StatelessWidget {
  const NavigationBottomPanel({
    required this.station,
    required this.remainingMeters,
    required this.remainingSeconds,
    required this.isFollowingUser,
    required this.onRecenter,
    required this.onExit,
    super.key,
  });

  final PrototypeStation station;
  final int remainingMeters;
  final int remainingSeconds;
  final bool isFollowingUser;
  final VoidCallback onRecenter;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final etaMinutes = (remainingSeconds / 60).ceil().clamp(1, 999);
    final arrival = DateTime.now().add(Duration(seconds: remainingSeconds));
    final arrivalLabel = _formatTime(arrival);
    final distanceLabel = remainingMeters >= 1000
        ? '${(remainingMeters / 1000).toStringAsFixed(1)} km'
        : '$remainingMeters m';

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      child: Material(
        color: SunvineColors.canvas,
        borderRadius: BorderRadius.circular(20),
        elevation: 6,
        shadowColor: const Color(0x28000712),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: SunvineColors.border),
          ),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '$etaMinutes min',
                              style: const TextStyle(
                                color: SunvineColors.navy,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: SunvineColors.primary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                distanceLabel,
                                style: const TextStyle(
                                  color: SunvineColors.navy,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Arrive $arrivalLabel • ${station.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: SunvineColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isFollowingUser) ...[
                    IconButton.filledTonal(
                      onPressed: onRecenter,
                      style: IconButton.styleFrom(
                        backgroundColor: SunvineColors.subtle,
                        foregroundColor: SunvineColors.navy,
                      ),
                      icon: const Icon(Icons.my_location_rounded),
                      tooltip: 'Re-center',
                    ),
                    const SizedBox(width: 8),
                  ],
                  FilledButton(
                    onPressed: onExit,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFDC2626),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Exit',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatTime(DateTime dt) {
    final hour24 = dt.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    return '$hour12:$min $period';
  }
}
