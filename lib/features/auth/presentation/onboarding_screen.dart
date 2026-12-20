import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../shared/widgets/sunvine_widgets.dart';
import 'login_screen.dart';

class _IntroSlide {
  const _IntroSlide({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _pageIndex = 0;

  static const _slides = [
    _IntroSlide(
      title: 'Discover',
      subtitle: 'Select the nearest charging station on the map or the one you prefer according to your needs, you can easily create a route for it.',
      icon: Icons.ev_station_rounded,
    ),
    _IntroSlide(
      title: 'Charge',
      subtitle: 'Reach the charger and start charging your EV. Real time monitoring of your charging session.',
      icon: Icons.electric_bolt_rounded,
    ),
    _IntroSlide(
      title: 'Pay',
      subtitle: 'Add money to your Sunvine wallet and charge your vehicle hassle free.',
      icon: Icons.account_balance_wallet_rounded,
    ),
  ];

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 520,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: _pageIndex < _slides.length - 1
                      ? GestureDetector(
                          onTap: _goToLogin,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: SunvinePalette.of(context).surfaceMuted,
                              borderRadius: BorderRadius.circular(
                                SunvineRadii.pill,
                              ),
                            ),
                            child: Text(
                              'Skip',
                              style: TextStyle(
                                color: SunvinePalette.of(context).textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        )
                      : const SizedBox(height: 34),
                ),
                const SizedBox(height: 16),
                const SunvineWordmark(fontSize: 34),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _slides.length,
                    onPageChanged: (i) => setState(() => _pageIndex = i),
                    itemBuilder: (context, index) {
                      final slide = _slides[index];
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _CoralBlobIllustration(icon: slide.icon),
                          const SizedBox(height: 36),
                          Text(
                            slide.title,
                            style: TextStyle(
                              color: SunvinePalette.of(context).textPrimary,
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            slide.subtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: SunvinePalette.of(context).textSecondary,
                              fontSize: 15,
                              height: 1.45,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_slides.length, (i) {
                    final active = i == _pageIndex;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      width: active ? 10 : 8,
                      height: active ? 10 : 8,
                      decoration: BoxDecoration(
                        color: active
                            ? SunvineColors.primary
                            : SunvinePalette.of(context).border,
                        shape: BoxShape.circle,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: 'Getting Started',
                  onPressed: () {
                    if (_pageIndex < _slides.length - 1) {
                      _controller.nextPage(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOut,
                      );
                    } else {
                      _goToLogin();
                    }
                  },
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CoralBlobIllustration extends StatelessWidget {
  const _CoralBlobIllustration({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final size = (MediaQuery.of(context).size.height * 0.24).clamp(
      160.0,
      220.0,
    );
    return SizedBox(
      width: size + 20,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -0.22,
            child: Container(
              width: size * 0.94,
              height: size * 0.84,
              decoration: BoxDecoration(
                color: SunvineColors.warmCream,
                borderRadius: BorderRadius.circular(64),
              ),
            ),
          ),
          Transform.rotate(
            angle: 0.16,
            child: Container(
              width: size * 0.78,
              height: size * 0.78,
              decoration: BoxDecoration(
                color: SunvineColors.primary.withValues(alpha: 0.32),
                borderRadius: BorderRadius.circular(52),
              ),
            ),
          ),
          Container(
            width: size * 0.44,
            height: size * 0.44,
            decoration: const BoxDecoration(
              color: SunvineColors.navy,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: size * 0.21, color: SunvineColors.primary),
          ),
        ],
      ),
    );
  }
}
