import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../shared/widgets/sunvine_widgets.dart';
import '../../support/presentation/miles_membership_screen.dart';
import 'add_credits_sheet.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  double _balance = 0;

  void _openAddCredits() {
    showSunvineSheet<void>(
      context: context,
      transparent: true,
      builder: (_) => AddCreditsSheet(
        onAdded: (amount) => setState(() => _balance += amount),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(18, topPad + 18, 18, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0D1B3E), Color(0xFF282038)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  const SunvineWordmark(color: Colors.white, fontSize: 24),
                  const SizedBox(height: 6),
                  const Text(
                    "Shubh's Wallet",
                    style: TextStyle(color: Colors.white, fontSize: 15),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '₹ ${_balance.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Balance (Exclusive of Sunvine Coins)',
                            style: TextStyle(
                              color: Color(0xFFCBD5E1),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: _openAddCredits,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            '+ Add Credits',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ResponsiveContent(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            SunvineColors.warmCream,
                            SunvineColors.greenHeaderEnd,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(SunvineRadii.card),
                        border: Border.all(
                          color: SunvineColors.primary.withValues(alpha: 0.4),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Available Sunvine Coins >',
                                style: TextStyle(
                                  color: SunvineColors.navy,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                '0  ⚡',
                                style: TextStyle(
                                  color: SunvineColors.navy,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          Spacer(),
                          Icon(
                            Icons.savings_rounded,
                            size: 46,
                            color: SunvineColors.navy,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    MilesBannerCard(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MilesMembershipScreen(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Sunvine Wallet Activity',
                      style: TextStyle(
                        color: SunvineColors.navy,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_balance == 0)
                      const Center(
                        child: EmptyStateView(
                          icon: Icons.account_balance_wallet_outlined,
                          title: 'No payment history found',
                          subtitle: 'Top up your wallet to view charging & credit transactions.',
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: SunvineColors.subtle,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: SunvineColors.border),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              color: SunvineColors.success,
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Prototype Wallet Top-Up',
                                style: TextStyle(
                                  color: SunvineColors.navy,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '+ ₹${_balance.toStringAsFixed(0)}',
                              style: const TextStyle(
                                color: SunvineColors.success,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
