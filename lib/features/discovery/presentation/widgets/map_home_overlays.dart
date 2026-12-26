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
    required this.availableCount,
    required this.fastCount,
    required this.sunvineCount,
    required this.onVehicleChanged,
    required this.onToggleAvailable,
    required this.onToggleFast,
    required this.onToggleSunvineOwned,
    this.onSearchTap,
    this.showScrim = true,
    super.key,
  });

  final String selectedVehicle;
  final bool onlyAvailable;
  final bool onlyFast;
  final bool onlySunvineOwned;
  final int availableCount;
  final int fastCount;
  final int sunvineCount;
  final ValueChanged<String> onVehicleChanged;
  final VoidCallback onToggleAvailable;
  final VoidCallback onToggleFast;
  final VoidCallback onToggleSunvineOwned;
  final VoidCallback? onSearchTap;
  final bool showScrim;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    const pillShadow = [
      BoxShadow(color: Color(0x14000712), blurRadius: 10, offset: Offset(0, 3)),
    ];
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compactHeader = constraints.maxWidth < 330;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: InkWell(
                          onTap: () => showSunvineSheet<void>(
                            context: context,
                            transparent: true,
                            builder: (_) => VehicleSheet(
                              initialVehicle: selectedVehicle,
                              onApply: onVehicleChanged,
                            ),
                          ),
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: compactHeader ? 8 : 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: p.surface,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: p.border),
                              boxShadow: pillShadow,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (compactHeader)
                                  Icon(
                                    selectedVehicle.startsWith('2')
                                        ? Icons.two_wheeler_rounded
                                        : Icons.directions_car_rounded,
                                    color: p.textPrimary,
                                    size: 18,
                                  )
                                else
                                  Flexible(
                                    child: Text(
                                      selectedVehicle,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: p.textPrimary,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                const SizedBox(width: 2),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  color: p.textSecondary,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (compactHeader)
                      _SegmentPill(
                        label: onlySunvineOwned ? 'Sunvine' : 'All EV',
                        active: onlySunvineOwned,
                        onTap: onToggleSunvineOwned,
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: p.border),
                          boxShadow: pillShadow,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _SegmentPill(
                              label: 'All EV',
                              active: !onlySunvineOwned,
                              onTap: () {
                                if (onlySunvineOwned) onToggleSunvineOwned();
                              },
                            ),
                            _SegmentPill(
                              label: 'Sunvine',
                              active: onlySunvineOwned,
                              onTap: () {
                                if (!onlySunvineOwned) onToggleSunvineOwned();
                              },
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(width: 6),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: p.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: p.border),
                        boxShadow: pillShadow,
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => showSunvineSheet<void>(
                          context: context,
                          transparent: true,
                          builder: (_) => const FilterSheet(),
                        ),
                        icon: Icon(
                          Icons.tune_rounded,
                          color: p.textPrimary,
                          size: 18,
                        ),
                        tooltip: 'Filters',
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ProfileHubScreen(),
                        ),
                      ),
                      borderRadius: BorderRadius.circular(18),
                      child: const CircleAvatar(
                        radius: 18,
                        backgroundColor: SunvineColors.navy,
                        child: Icon(
                          Icons.person_rounded,
                          color: SunvineColors.primary,
                          size: 19,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: onSearchTap,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: p.border),
                      boxShadow: pillShadow,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.search_rounded,
                          color: p.textSecondary,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Search city, area or chargers...',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.textSecondary,
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SegmentPill extends StatelessWidget {
  const _SegmentPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: active ? SunvineColors.navy : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : p.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
