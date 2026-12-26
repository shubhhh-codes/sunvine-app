import 'package:material_ui/material_ui.dart';

import '../core/network/sunvine_api_client.dart';
import '../core/security/app_integrity_guard.dart';
import '../features/auth/data/auth_session_store.dart';
import '../features/auth/presentation/login_screen.dart';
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
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  bool _handlingUnauthorized = false;

  @override
  void initState() {
    super.initState();
    SunvineApiClient.onUnauthorized = _handleUnauthorized;
  }

  Future<void> _handleUnauthorized() async {
    if (_handlingUnauthorized) return;
    _handlingUnauthorized = true;
    try {
      await widget.sessionStore.clearSession();
      final nav = _navigatorKey.currentState;
      if (nav != null) {
        nav.pushAndRemoveUntil(
          MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
          (_) => false,
        );
      }
    } finally {
      _handlingUnauthorized = false;
    }
  }

  @override
  void dispose() {
    if (SunvineApiClient.onUnauthorized == _handleUnauthorized) {
      SunvineApiClient.onUnauthorized = null;
    }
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
          navigatorKey: _navigatorKey,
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

class _GateDecision {
  const _GateDecision({
    required this.allowed,
    required this.loggedIn,
    this.blockReason,
  });

  final bool allowed;
  final bool loggedIn;
  final String? blockReason;
}

class _AuthGateState extends State<_AuthGate> {
  late Future<_GateDecision> _sessionFuture;

  @override
  void initState() {
    super.initState();
    _sessionFuture = _evaluate();
  }

  Future<_GateDecision> _evaluate() async {
    final integrity = await AppIntegrityGuard.verify();
    if (!integrity.allowed) {
      return _GateDecision(
        allowed: false,
        loggedIn: false,
        blockReason: integrity.reason,
      );
    }
    final loggedIn = await widget.sessionStore.isLoggedIn();
    return _GateDecision(allowed: true, loggedIn: loggedIn);
  }

  void _retry() {
    setState(() {
      _sessionFuture = _evaluate();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_GateDecision>(
      future: _sessionFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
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
        final decision = snapshot.data!;
        if (!decision.allowed) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.security_rounded,
                      color: SunvineColors.error,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unsupported Environment',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      decision.blockReason ??
                          'Cloned or tampered app environment is not allowed.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return decision.loggedIn ? const RootShell() : const OnboardingScreen();
      },
    );
  }
}
