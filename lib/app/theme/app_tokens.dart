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
