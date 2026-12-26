import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';

class SunvineNavDestination {
  const SunvineNavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class SunvineBottomNavBar extends StatelessWidget {
  const SunvineBottomNavBar({
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const destinations = <SunvineNavDestination>[
    SunvineNavDestination(
      label: 'Map',
      icon: Icons.map_outlined,
      selectedIcon: Icons.map_rounded,
    ),
    SunvineNavDestination(
      label: 'Wallet',
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet_rounded,
    ),
    SunvineNavDestination(
      label: 'Sessions',
      icon: Icons.ev_station_outlined,
      selectedIcon: Icons.ev_station_rounded,
    ),
    SunvineNavDestination(
      label: 'Buzz',
      icon: Icons.travel_explore_outlined,
      selectedIcon: Icons.travel_explore_rounded,
    ),
    SunvineNavDestination(
      label: 'Trips',
      icon: Icons.alt_route_rounded,
      selectedIcon: Icons.alt_route_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = SunvinePalette.of(context);
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final pillColor = palette.isDark
        ? SunvineColors.primary.withValues(alpha: 0.18)
        : SunvineColors.selectedGreenBg;
    final activeColor = palette.isDark
        ? SunvineColors.primary
        : SunvineColors.navy;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.border)),
      ),
      padding: EdgeInsets.fromLTRB(8, 6, 8, bottomPad + 6),
      child: Row(
        children: [
          for (var i = 0; i < destinations.length; i++)
            Expanded(
              child: _NavBarItem(
                destination: destinations[i],
                selected: currentIndex == i,
                pillColor: pillColor,
                activeColor: activeColor,
                inactiveColor: palette.textSecondary,
                onTap: () => onTap(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.destination,
    required this.selected,
    required this.pillColor,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  final SunvineNavDestination destination;
  final bool selected;
  final Color pillColor;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 240);
    final color = selected ? activeColor : inactiveColor;
    return Semantics(
      selected: selected,
      button: true,
      label: destination.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: AnimatedContainer(
            duration: duration,
            curve: Curves.easeInOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              color: selected ? pillColor : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedScale(
                  scale: selected ? 1.06 : 1.0,
                  duration: duration,
                  curve: Curves.easeInOutCubic,
                  child: Icon(
                    selected ? destination.selectedIcon : destination.icon,
                    color: color,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
