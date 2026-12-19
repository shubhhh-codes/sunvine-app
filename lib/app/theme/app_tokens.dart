import 'package:material_ui/material_ui.dart';

/// Official brand & semantic tokens derived from https://sunvine.in/
abstract final class SunvineColors {
  static const Color primary = Color(0xFFB0CB1F); // --sunvin-global-color
  static const Color primaryDark = Color(0xFF191E00); // deep olive accent
  static const Color navy = Color(0xFF000712); // --sunvin-secondary-color
  static const Color deepLink = Color(0xFF00112E); // --sunvin-link-color-normal
  static const Color electricBlue = Color(0xFF0B3DFF);

  static const Color canvas = Color(0xFFFFFFFF);
  static const Color subtle = Color(0xFFEBEFF3); // --sunvin-light-color
  static const Color warmCream = Color(0xFFF4F0DF); // sunvine.in hero cream
  static const Color muted = Color(0xFFF4F6F8);
  static const Color border = Color(0xFFE2E8F0);

  static const Color textPrimary = Color(0xFF000712);
  static const Color textBody = Color(0xFF303030); // --sunvin-blackish-color
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  static const Color success = Color(0xFF16A34A);
  static const Color successBg = Color(0xFFECFDF5);
  static const Color selectedGreenBg = Color(0xFFECF5C8);
  static const Color selectedGreenBorder = Color(0xFFB0CB1F);

  static const Color error = Color(0xFFDC2626);
  static const Color errorBg = Color(0xFFFEE2E2);
  static const Color coralSoft = Color(0xFFB0CB1F);
  static const Color couponTint = Color(0xFFF4F0DF);

  static const Color milesBg = Color(0xFF000712);
  static const Color milesCard = Color(0xFF121826);
  static const Color milesGold = Color(0xFFB0CB1F);
  static const Color milesGoldLight = Color(0xFFD9EB73);

  static const Color greenHeaderStart = Color(0xFFF4F0DF);
  static const Color greenHeaderEnd = Color(0xFFE4EEB0);
  static const Color tealBanner = Color(0xFFB0CB1F);
}

abstract final class SunvineRadii {
  static const double button = 14;
  static const double card = 18;
  static const double sheet = 24;
  static const double pill = 999;
}

class SunvinePalette {
  const SunvinePalette._({
    required this.isDark,
    required this.surface,
    required this.surfaceMuted,
    required this.selectedCardBg,
    required this.vehicleChipBg,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.chipSelectedBg,
    required this.chipSelectedFg,
  });

  final bool isDark;
  final Color surface;
  final Color surfaceMuted;
  final Color selectedCardBg;
  final Color vehicleChipBg;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color chipSelectedBg;
  final Color chipSelectedFg;

  static SunvinePalette of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return const SunvinePalette._(
        isDark: true,
        surface: Color(0xFF0E1525),
        surfaceMuted: Color(0xFF162033),
        selectedCardBg: Color(0xFF131E18),
        vehicleChipBg: Color(0xFF1E293B),
        border: Color(0xFF26334D),
        textPrimary: Color(0xFFF8FAFC),
        textSecondary: Color(0xFF94A3B8),
        chipSelectedBg: SunvineColors.primary,
        chipSelectedFg: SunvineColors.navy,
      );
    }
    return const SunvinePalette._(
      isDark: false,
      surface: SunvineColors.canvas,
      surfaceMuted: SunvineColors.muted,
      selectedCardBg: Color(0xFFFAFDF0),
      vehicleChipBg: SunvineColors.warmCream,
      border: SunvineColors.border,
      textPrimary: SunvineColors.navy,
      textSecondary: SunvineColors.textSecondary,
      chipSelectedBg: SunvineColors.navy,
      chipSelectedFg: Colors.white,
    );
  }
}
