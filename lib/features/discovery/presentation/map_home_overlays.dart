import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../shared/widgets/sunvine_widgets.dart';
import '../../support/presentation/miles_membership_screen.dart';
import '../../support/presentation/profile_hub_screen.dart';
import 'filter_sheet.dart';
import 'vehicle_sheet.dart';

class MapTopOverlay extends StatelessWidget {
  const MapTopOverlay({
    required this.selectedVehicle,
    required this.onlyAvailable,
    required this.onlyFast,
    required this.showBanner,
    required this.onVehicleChanged,
    required this.onToggleAvailable,
    required this.onToggleFast,
    required this.onDismissBanner,
    super.key,
  });

  final String selectedVehicle;
  final bool onlyAvailable;
  final bool onlyFast;
  final bool showBanner;
  final ValueChanged<String> onVehicleChanged;
  final VoidCallback onToggleAvailable;
  final VoidCallback onToggleFast;
  final VoidCallback onDismissBanner;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return Container(
      padding: EdgeInsets.fromLTRB(14, topPad + 8, 14, 10),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xCC0D1B3E), Color(0x000D1B3E)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => showModalBottomSheet<void>(
                  context: context,
                  backgroundColor: Colors.transparent,
                  builder: (_) => VehicleSheet(
                    initialVehicle: selectedVehicle,
                    onApply: onVehicleChanged,
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(SunvineRadii.pill),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.two_wheeler_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        selectedVehicle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const MilesMembershipScreen(),
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: SunvineColors.milesBg,
                    borderRadius: BorderRadius.circular(SunvineRadii.pill),
                    border: Border.all(color: SunvineColors.milesGold),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        color: SunvineColors.milesGoldLight,
                        size: 14,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'MILES',
                        style: TextStyle(
                          color: SunvineColors.milesGoldLight,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ProfileHubScreen(),
                  ),
                ),
                child: const CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person_rounded, color: SunvineColors.navy),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: SunvineColors.canvas,
                    borderRadius: BorderRadius.circular(SunvineRadii.pill),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        color: SunvineColors.textMuted,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Search Charger...',
                        style: TextStyle(
                          color: SunvineColors.textMuted,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const FilterSheet(),
                ),
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: const BoxDecoration(
                    color: SunvineColors.canvas,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: SunvineColors.navy,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChipPill(
                  label: 'Available',
                  selected: onlyAvailable,
                  icon: Icons.check_circle_outline_rounded,
                  onTap: onToggleAvailable,
                ),
                const SizedBox(width: 8),
                FilterChipPill(
                  label: 'Highly Reliable',
                  selected: false,
                  icon: Icons.auto_awesome_rounded,
                  iconColor: SunvineColors.success,
                  onTap: () {},
                ),
                const SizedBox(width: 8),
                FilterChipPill(
                  label: 'Fast charger',
                  selected: onlyFast,
                  icon: Icons.bolt_rounded,
                  iconColor: SunvineColors.primary,
                  onTap: onToggleFast,
                ),
              ],
            ),
          ),
          if (showBanner) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    SunvineColors.warmCream,
                    SunvineColors.greenHeaderEnd,
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.notifications_active_rounded,
                    color: SunvineColors.navy,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "What's New : Charger Reservations",
                          style: TextStyle(
                            color: SunvineColors.navy,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Plan ahead. Skip the wait. Stay charged.',
                          style: TextStyle(
                            color: SunvineColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: onDismissBanner,
                    child: const Icon(
                      Icons.close_rounded,
                      color: SunvineColors.navy,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
