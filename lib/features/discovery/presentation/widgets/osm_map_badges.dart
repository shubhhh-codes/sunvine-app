import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../data/station_clustering.dart';

class OsmClusterBadge extends StatelessWidget {
  const OsmClusterBadge({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.fromLTRB(4, 3, 8, 3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0x220F172A)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000712),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: SunvineColors.primary.withValues(alpha: 0.28),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.bolt_rounded,
                size: 11,
                color: Color(0xFF4D6600),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              formatClusterCount(count),
              style: const TextStyle(
                color: SunvineColors.navy,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OsmUserLocationMarker extends StatelessWidget {
  const OsmUserLocationMarker({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SunvineColors.primary.withValues(alpha: 0.28),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: SunvineColors.navy,
          shape: BoxShape.circle,
          border: Border.all(color: SunvineColors.primary, width: 2.5),
        ),
        child: const Icon(
          Icons.directions_car_rounded,
          color: Colors.white,
          size: 15,
        ),
      ),
    );
  }
}
