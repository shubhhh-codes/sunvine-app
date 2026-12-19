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
  final bool showScrim;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 400;

    final content = SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompactBar = constraints.maxWidth < 360;
          return Padding(
            padding: EdgeInsets.fromLTRB(16, 10, 16, showScrim ? 16 : 8),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(child: _buildSearchBar(context, isCompactBar)),
                        const SizedBox(width: 12),
                        _ProfileButton(),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.white,
                          Colors.white,
                          Colors.transparent,
                        ],
                        stops: [0.0, 0.90, 1.0],
                      ).createShader(bounds),
                      blendMode: BlendMode.dstIn,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(right: 16),
                        child: Row(
                          children: [
                            FilterChipPill(
                              label: 'Available ($availableCount)',
                              selected: onlyAvailable,
                              icon: Icons.check_circle_outline_rounded,
                              onTap: onToggleAvailable,
                            ),
                            const SizedBox(width: 8),
                            FilterChipPill(
                              label: 'Fast DC ($fastCount)',
                              selected: onlyFast,
                              icon: Icons.bolt_rounded,
                              iconColor: SunvineColors.primary,
                              onTap: onToggleFast,
                            ),
                            const SizedBox(width: 8),
                            FilterChipPill(
                              label: isNarrow
                                  ? 'Sunvine ($sunvineCount)'
                                  : 'Sunvine Only ($sunvineCount)',
                              selected: onlySunvineOwned,
                              icon: Icons.verified_rounded,
                              iconColor: SunvineColors.success,
                              onTap: onToggleSunvineOwned,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );

    if (!showScrim) return content;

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
        content,
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context, bool isNarrow) {
    final palette = SunvinePalette.of(context);
    return Container(
      height: 48,
      padding: const EdgeInsets.only(left: 6, right: 4),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(SunvineRadii.pill),
        border: Border.all(color: palette.border),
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
            onTap: () => showSunvineSheet<void>(
              context: context,
              transparent: true,
              builder: (_) => VehicleSheet(
                initialVehicle: selectedVehicle,
                onApply: onVehicleChanged,
              ),
            ),
            borderRadius: BorderRadius.circular(SunvineRadii.pill),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isNarrow ? 8 : 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: palette.vehicleChipBg,
                  borderRadius: BorderRadius.circular(SunvineRadii.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.electric_bolt_rounded,
                      color: palette.isDark
                          ? SunvineColors.primary
                          : SunvineColors.navy,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isNarrow && selectedVehicle.startsWith('2-')
                          ? '2W'
                          : selectedVehicle,
                      style: TextStyle(
                        color: palette.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: palette.textPrimary,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Search chargers...',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: palette.textSecondary, fontSize: 14),
            ),
          ),
          SizedBox(
            width: 48,
            height: 48,
            child: IconButton(
              onPressed: () => showSunvineSheet<void>(
                context: context,
                transparent: true,
                builder: (_) => const FilterSheet(),
              ),
              icon: Icon(
                Icons.tune_rounded,
                color: palette.textPrimary,
                size: 20,
              ),
              tooltip: 'Filters',
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Material(
      color: SunvineColors.navy,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ProfileHubScreen()),
        ),
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: 48,
          height: 48,
          child: Icon(
            Icons.person_rounded,
            color: SunvineColors.primary,
            size: 22,
          ),
        ),
      ),
    );
  }
}
