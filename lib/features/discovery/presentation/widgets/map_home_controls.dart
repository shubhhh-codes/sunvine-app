import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';

class ChargeNowPill extends StatelessWidget {
  const ChargeNowPill({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    final bg = p.isDark ? SunvineColors.primary : SunvineColors.navy;
    final fg = p.isDark ? SunvineColors.navy : Colors.white;
    final iconColor = p.isDark ? SunvineColors.navy : SunvineColors.primary;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(999),
      elevation: 4,
      shadowColor: const Color(0x30000712),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bolt_rounded, color: iconColor, size: 19),
              const SizedBox(width: 6),
              Text(
                'Charge now',
                style: TextStyle(
                  color: fg,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MapCircleBtn extends StatelessWidget {
  const MapCircleBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return Tooltip(
      message: tooltip,
      child: Material(
        color: p.surface,
        shape: CircleBorder(side: BorderSide(color: p.border)),
        elevation: 3,
        shadowColor: const Color(0x18000712),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, color: p.textPrimary, size: 20),
          ),
        ),
      ),
    );
  }
}

class DockedSearchCard extends StatelessWidget {
  const DockedSearchCard({required this.onTap, super.key});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(SunvineRadii.sheet),
        ),
        border: Border(top: BorderSide(color: p.border)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: p.surfaceMuted,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.border),
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: p.textSecondary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Search city, area or chargers...',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.textSecondary, fontSize: 13.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
