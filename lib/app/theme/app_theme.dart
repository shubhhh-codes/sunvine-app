import 'package:material_ui/material_ui.dart';

import 'app_tokens.dart';

class SunvineThemeController extends ValueNotifier<ThemeMode> {
  SunvineThemeController([super.value = ThemeMode.system]);
}

class SunvineThemeScope extends InheritedNotifier<SunvineThemeController> {
  const SunvineThemeScope({
    required SunvineThemeController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static SunvineThemeController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<SunvineThemeScope>()
        ?.notifier;
  }
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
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

ThemeData buildDarkAppTheme() {
  const darkSurface = Color(0xFF0E1525);
  const darkBg = Color(0xFF070C16);
  const darkBorder = Color(0xFF26334D);
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: darkBg,
    colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.dark,
      seedColor: SunvineColors.primary,
      primary: SunvineColors.primary,
      onPrimary: SunvineColors.navy,
      secondary: SunvineColors.primary,
      surface: darkSurface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: darkSurface,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    dividerColor: darkBorder,
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: darkSurface,
      constraints: BoxConstraints(maxWidth: double.infinity),
    ),
  );
}

class SunvineThemeSelector extends StatelessWidget {
  const SunvineThemeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SunvineThemeScope.maybeOf(context);
    if (controller == null) return const SizedBox.shrink();
    final palette = SunvinePalette.of(context);
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: controller,
      builder: (context, mode, _) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(SunvineRadii.card),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Appearance',
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                selected: {mode},
                onSelectionChanged: (s) => controller.value = s.first,
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: Icon(Icons.brightness_auto_rounded, size: 16),
                    label: Text('Auto'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: Icon(Icons.light_mode_rounded, size: 16),
                    label: Text('Light'),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: Icon(Icons.dark_mode_rounded, size: 16),
                    label: Text('Dark'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
