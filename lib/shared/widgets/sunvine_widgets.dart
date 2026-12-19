import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';

export 'sunvine_sheet.dart';

class SunvineWordmark extends StatelessWidget {
  const SunvineWordmark({
    this.color = SunvineColors.navy,
    this.fontSize = 32,
    super.key,
  });

  final Color color;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.bolt_rounded, color: SunvineColors.primary, size: fontSize),
        const SizedBox(width: 4),
        Text(
          'sunvine',
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.0,
          ),
        ),
      ],
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.backgroundColor = SunvineColors.primary,
    this.foregroundColor = SunvineColors.navy,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SunvineRadii.button),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        child: Text(label),
      ),
    );
  }
}

class FilterChipPill extends StatelessWidget {
  const FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.iconColor,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final palette = SunvinePalette.of(context);
    final bg = selected ? palette.chipSelectedBg : palette.surface;
    final fg = selected ? palette.chipSelectedFg : palette.textPrimary;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(SunvineRadii.pill),
      elevation: selected ? 0 : 2,
      shadowColor: const Color(0x180D1B3E),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SunvineRadii.pill),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SunvineRadii.pill),
            border: selected ? null : Border.all(color: palette.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 16,
                  color: selected ? fg : (iconColor ?? palette.textPrimary),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    required this.label,
    required this.isSuccess,
    this.icon,
    super.key,
  });

  final String label;
  final bool isSuccess;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = isSuccess ? SunvineColors.success : SunvineColors.error;
    final bg = isSuccess ? SunvineColors.successBg : SunvineColors.errorBg;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(SunvineRadii.pill),
        border: Border.all(color: fg.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.ctaLabel,
    this.onCtaPressed,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? ctaLabel;
  final VoidCallback? onCtaPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 112,
            height: 112,
            decoration: const BoxDecoration(
              color: SunvineColors.muted,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 52, color: SunvineColors.navy),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(
              color: SunvineColors.navy,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: SunvineColors.textSecondary,
              fontSize: 14,
              height: 1.4,
            ),
          ),
          if (ctaLabel != null && onCtaPressed != null) ...[
            const SizedBox(height: 28),
            PrimaryButton(label: ctaLabel!, onPressed: onCtaPressed),
          ],
        ],
      ),
    );
  }
}
