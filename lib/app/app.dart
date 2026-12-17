import 'package:material_ui/material_ui.dart';

import '../features/auth/presentation/onboarding_screen.dart';
import 'config/app_environment.dart';
import 'theme/app_theme.dart';

class SunvineApp extends StatelessWidget {
  const SunvineApp({required this.environment, super.key});

  final AppEnvironment environment;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sunvine EV',
      debugShowCheckedModeBanner: environment != AppEnvironment.production,
      theme: buildAppTheme(),
      home: const OnboardingScreen(),
    );
  }
}
