import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../shared/widgets/sunvine_widgets.dart';

class SparkyAssistantScreen extends StatelessWidget {
  const SparkyAssistantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sparky • Online')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 12),
            const CircleAvatar(
              radius: 36,
              backgroundColor: SunvineColors.navy,
              child: Icon(
                Icons.smart_toy_rounded,
                color: Colors.white,
                size: 36,
              ),
            ),
            const SizedBox(height: 14),
            Text.rich(
              TextSpan(
                text: "Hi Shubh, I'm ",
                style: TextStyle(
                  color: SunvinePalette.of(context).textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
                children: const [
                  TextSpan(
                    text: 'Sparky',
                    style: TextStyle(color: SunvineColors.electricBlue),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Your EV charging assistant.',
              style: TextStyle(color: SunvinePalette.of(context).textSecondary),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.45,
                children: const [
                  _TopicCard(Icons.bolt_rounded, 'Charging'),
                  _TopicCard(Icons.wallet_rounded, 'Wallet & Payments'),
                  _TopicCard(Icons.receipt_rounded, 'Billing & Invoices'),
                  _TopicCard(Icons.refresh_rounded, 'Refunds'),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Ask Sparky anything...',
                  filled: true,
                  fillColor: SunvinePalette.of(context).surfaceMuted,
                  suffixIcon: const Icon(Icons.arrow_upward_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(SunvineRadii.pill),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard(this.icon, this.title);

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final p = SunvinePalette.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(SunvineRadii.card),
        border: Border.all(color: p.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: SunvineColors.electricBlue),
          const Spacer(),
          Text(
            title,
            style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class SimpleTabEmptyScreen extends StatelessWidget {
  const SimpleTabEmptyScreen({
    required this.title,
    required this.icon,
    super.key,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: EmptyStateView(
          icon: icon,
          title: 'No $title yet',
          subtitle: 'Your $title records will appear here once available.',
        ),
      ),
    );
  }
}
