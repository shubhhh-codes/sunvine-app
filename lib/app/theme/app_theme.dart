import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: SunvineColors.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: SunvineColors.primary,
      primary: SunvineColors.primary,
      onPrimary: SunvineColors.navy,
      secondary: SunvineColors.navy,
      surface: SunvineColors.canvas,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: SunvineColors.canvas,
      foregroundColor: SunvineColors.navy,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: SunvineColors.navy,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    dividerColor: SunvineColors.border,
    bottomSheetTheme: const BottomSheetThemeData(
      constraints: BoxConstraints(maxWidth: double.infinity),
    ),
  );
}
