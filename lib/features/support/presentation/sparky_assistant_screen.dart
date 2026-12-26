import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/platform/sunvine_platform_bridge.dart';
import '../../../shared/widgets/sunvine_widgets.dart';

class SparkyAssistantScreen extends StatefulWidget {
  const SparkyAssistantScreen({super.key});

  @override
  State<SparkyAssistantScreen> createState() => _SparkyAssistantScreenState();
}

class _SparkyAssistantScreenState extends State<SparkyAssistantScreen> {
  static const String _supportPhone = '18004104844';
  static const String _supportPhoneDisplay = '1800 410 4844';
  static const String _whatsappUrl =
      'https://wa.me/9118004104844?text=Hi%20Sunvine%20EV%20Support%2C%20I%20need%20help%20with%20my%20charging%20session.';

  int _selectedTopic = 0;

  static const _topics = [
    (
      Icons.bolt_rounded,
      'Charging',
      [
        (
          'How do I start a charging session?',
          'Tap the QR Scan button on the Map or Sessions tab, scan the Sunvine charger sticker, confirm the connector & tariff, and tap Start Charging.',
        ),
        (
          'Why did my start request time out?',
          'If a charger takes longer to respond, check the Sessions tab before retrying. Sunvine preserves your request identity and reconciles automatically.',
        ),
      ],
    ),
    (
      Icons.wallet_rounded,
      'Wallet & Payments',
      [
        (
          'How does wallet hold work?',
          'A minimum balance is held when charging starts. As energy is metered, your wallet settles incrementally and any unused hold is released on stop.',
        ),
        (
          'My top-up succeeded but balance did not update',
          'Pull down to refresh Wallet. If the payment cleared, contact Support with your Razorpay reference or phone number.',
        ),
      ],
    ),
    (
      Icons.receipt_rounded,
      'Billing & Invoices',
      [
        (
          'Where do I get my GST receipt?',
          'Open the Sessions tab, select any completed session, and tap Share or Print / Save PDF on the GST Tax Invoice.',
        ),
        (
          'What is Provisional Review?',
          'If a charger loses connectivity before sending the final meter reading, the session is marked for Finance review so you are never overcharged.',
        ),
      ],
    ),
    (
      Icons.refresh_rounded,
      'Refunds',
      [
        (
          'When are unused holds released?',
          'Unused holds are released immediately when the charger confirms StopTransaction or within 30 seconds of a confirmed stop.',
        ),
        (
          'Need help with a dispute?',
          'Call our toll-free helpline at $_supportPhoneDisplay or message us on WhatsApp with your Session ID.',
        ),
      ],
    ),
  ];

  Future<void> _launch(String url) async {
    final ok = await SunvinePlatformBridge.openExternalUrl(url);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open app. Toll-free: $_supportPhoneDisplay'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    final topic = _topics[_selectedTopic];

    return Scaffold(
      appBar: AppBar(title: const Text('Sunvine Support')),
      body: ResponsiveContent(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Center(
              child: CircleAvatar(
                radius: 32,
                backgroundColor: SunvineColors.navy,
                child: Icon(
                  Icons.support_agent_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text.rich(
                TextSpan(
                  text: 'Need help? Ask ',
                  style: TextStyle(
                    color: p.textPrimary,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                  children: [
                    TextSpan(
                      text: 'Sparky',
                      style: TextStyle(
                        color: p.isDark
                            ? SunvineColors.primary
                            : SunvineColors.navy,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                'Quick answers & 24×7 toll-free support',
                style: TextStyle(color: p.textSecondary, fontSize: 13),
              ),
            ),
            const SizedBox(height: 18),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.75,
              children: [
                for (var i = 0; i < _topics.length; i++)
                  InkWell(
                    onTap: () => setState(() => _selectedTopic = i),
                    borderRadius: BorderRadius.circular(SunvineRadii.card),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: i == _selectedTopic
                            ? p.selectedCardBg
                            : p.surface,
                        borderRadius: BorderRadius.circular(SunvineRadii.card),
                        border: Border.all(
                          color: i == _selectedTopic
                              ? SunvineColors.selectedGreenBorder
                              : p.border,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _topics[i].$1,
                            color: i == _selectedTopic
                                ? SunvineColors.primary
                                : p.textSecondary,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _topics[i].$2,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: p.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              '${topic.$2} FAQs',
              style: TextStyle(
                color: p.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            ...topic.$3.map(
              (faq) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 0,
                color: p.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(SunvineRadii.card),
                  side: BorderSide(color: p.border),
                ),
                child: ExpansionTile(
                  title: Text(
                    faq.$1,
                    style: TextStyle(
                      color: p.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: Text(
                        faq.$2,
                        style: TextStyle(
                          color: p.textSecondary,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'Call $_supportPhoneDisplay',
                      onPressed: () => _launch('tel:$_supportPhone'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PrimaryButton(
                      label: 'WhatsApp',
                      backgroundColor: p.isDark
                          ? SunvineColors.primary
                          : SunvineColors.navy,
                      foregroundColor: p.isDark
                          ? SunvineColors.navy
                          : Colors.white,
                      onPressed: () => _launch(_whatsappUrl),
                    ),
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
