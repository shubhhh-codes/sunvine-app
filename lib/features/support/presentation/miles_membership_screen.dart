import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../shared/widgets/sunvine_widgets.dart';

class MilesBannerCard extends StatelessWidget {
  const MilesBannerCard({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(SunvineRadii.card),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: SunvineColors.milesBg,
          borderRadius: BorderRadius.circular(SunvineRadii.card),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.auto_awesome,
              color: SunvineColors.milesGoldLight,
              size: 20,
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Upgrade to Sunvine MILES @₹249/mo',
                    style: TextStyle(color: Color(0xFFE2E8F0), fontSize: 13),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Get 10% off + 5% coins cashback',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: SunvineColors.milesGold),
              ),
              child: const Text(
                'Buy Now',
                style: TextStyle(
                  color: SunvineColors.milesGoldLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MilesMembershipScreen extends StatelessWidget {
  const MilesMembershipScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SunvineColors.milesBg,
      appBar: AppBar(
        backgroundColor: SunvineColors.milesBg,
        foregroundColor: Colors.white,
        title: const Text('MILES', style: TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    SunvineColors.milesGoldLight,
                    SunvineColors.milesGold,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MEMBERSHIP',
                    style: TextStyle(
                      color: SunvineColors.milesBg,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'MILES',
                    style: TextStyle(
                      color: SunvineColors.milesBg,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text('Powering Every Mile you drive'),
                  SizedBox(height: 18),
                  Text(
                    '₹249/MONTH',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: SunvineColors.milesCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF2E2E36)),
              ),
              child: const Column(
                children: [
                  Text(
                    '15% savings on every charge',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Get 10% off every charging session and earn 5% back in Coins.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF9CA3AF)),
                  ),
                ],
              ),
            ),
            const Spacer(),
            SafeArea(
              top: false,
              child: PrimaryButton(
                label: 'Add Credits to Buy MILES',
                backgroundColor: SunvineColors.milesGold,
                foregroundColor: SunvineColors.milesBg,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
