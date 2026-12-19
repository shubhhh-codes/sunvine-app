import 'package:material_ui/material_ui.dart';

import '../features/auth/data/auth_session_store.dart';
import '../features/auth/presentation/onboarding_screen.dart';
import '../features/home/presentation/root_shell.dart';
import 'config/app_environment.dart';
import 'theme/app_theme.dart';
import 'theme/app_tokens.dart';

class SunvineApp extends StatefulWidget {
  const SunvineApp({
    required this.environment,
    this.sessionStore = const AuthSessionStore(),
    super.key,
  });

  final AppEnvironment environment;
  final AuthSessionStore sessionStore;

  @override
  State<SunvineApp> createState() => _SunvineAppState();
}

class _SunvineAppState extends State<SunvineApp> {
  final SunvineThemeController _themeController = SunvineThemeController();

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SunvineThemeScope(
      controller: _themeController,
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: _themeController,
        builder: (context, mode, _) => MaterialApp(
          title: 'Sunvine EV',
          debugShowCheckedModeBanner:
              widget.environment != AppEnvironment.production,
          theme: buildAppTheme(),
          darkTheme: buildDarkAppTheme(),
          themeMode: mode,
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: child ?? const SizedBox.shrink(),
          ),
          home: _AuthGate(sessionStore: widget.sessionStore),
        ),
      ),
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate({required this.sessionStore});

  final AuthSessionStore sessionStore;

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  late Future<bool> _sessionFuture;

  @override
  void initState() {
    super.initState();
    _sessionFuture = widget.sessionStore.isLoggedIn();
  }

  void _retry() {
    setState(() {
      _sessionFuture = widget.sessionStore.isLoggedIn();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _sessionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: SunvineColors.navy),
            ),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      color: SunvineColors.error,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Could not read saved session: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: _retry, child: const Text('Retry')),
                  ],
                ),
              ),
            ),
          );
        }
        return snapshot.data == true
            ? const RootShell()
            : const OnboardingScreen();
      },
    );
  }
}
