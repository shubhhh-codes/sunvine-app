import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_tokens.dart';

class StitchFilterChip extends StatelessWidget {
  const StitchFilterChip({
    required this.label,
    required this.active,
    required this.onTap,
    this.solidDark = false,
    super.key,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final bool solidDark;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    final bg = active
        ? (solidDark ? p.chipSelectedBg : p.selectedCardBg)
        : p.surface;
    final fg = active
        ? (solidDark ? p.chipSelectedFg : p.textPrimary)
        : p.textPrimary;
    final border = active
        ? (solidDark ? p.chipSelectedBg : SunvineColors.primary)
        : p.border;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border, width: active ? 1.4 : 1),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: fg,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
