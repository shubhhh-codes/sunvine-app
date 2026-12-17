import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../shared/widgets/sunvine_widgets.dart';
import '../../../support/presentation/profile_hub_screen.dart';
import '../sheets/filter_sheet.dart';
import '../sheets/vehicle_sheet.dart';

class MapTopOverlay extends StatelessWidget {
  const MapTopOverlay({
    required this.selectedVehicle,
    required this.onlyAvailable,
    required this.onlyFast,
    required this.onlySunvineOwned,
    required this.onVehicleChanged,
    required this.onToggleAvailable,
    required this.onToggleFast,
    required this.onToggleSunvineOwned,
    super.key,
  });

  final String selectedVehicle;
  final bool onlyAvailable;
  final bool onlyFast;
  final bool onlySunvineOwned;
  final ValueChanged<String> onVehicleChanged;
  final VoidCallback onToggleAvailable;
  final VoidCallback onToggleFast;
  final VoidCallback onToggleSunvineOwned;

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    SunvineColors.navy.withValues(alpha: 0.72),
                    SunvineColors.navy.withValues(alpha: 0.34),
                    SunvineColors.navy.withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.72, 1.0],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(14, topPad + 10, 14, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: SunvineColors.canvas,
                        borderRadius: BorderRadius.circular(SunvineRadii.pill),
                        border: Border.all(color: SunvineColors.border),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x18000712),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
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
                            borderRadius: BorderRadius.circular(
                              SunvineRadii.pill,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: SunvineColors.warmCream,
                                borderRadius: BorderRadius.circular(
                                  SunvineRadii.pill,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.electric_bolt_rounded,
                                    color: SunvineColors.navy,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    selectedVehicle,
                                    style: const TextStyle(
                                      color: SunvineColors.navy,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Search chargers...',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: SunvineColors.textMuted,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () => showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (_) => const FilterSheet(),
                            ),
                            icon: const Icon(
                              Icons.tune_rounded,
                              color: SunvineColors.navy,
                              size: 20,
                            ),
                            tooltip: 'Filters',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Material(
                    color: SunvineColors.navy,
                    shape: const CircleBorder(),
                    elevation: 3,
                    child: InkWell(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ProfileHubScreen(),
                        ),
                      ),
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                        width: 46,
                        height: 46,
                        child: Icon(
                          Icons.person_rounded,
                          color: SunvineColors.primary,
                          size: 22,
                        ),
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
                      label: 'Fast DC',
                      selected: onlyFast,
                      icon: Icons.bolt_rounded,
                      iconColor: SunvineColors.primary,
                      onTap: onToggleFast,
                    ),
                    const SizedBox(width: 8),
                    FilterChipPill(
                      label: 'Sunvine Only',
                      selected: onlySunvineOwned,
                      icon: Icons.verified_rounded,
                      iconColor: SunvineColors.success,
                      onTap: onToggleSunvineOwned,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
