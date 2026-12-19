import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/network/sunvine_api_client.dart';
import '../../../shared/widgets/sunvine_widgets.dart';
import '../../support/presentation/miles_membership_screen.dart';
import '../data/wallet_repository.dart';
import 'add_credits_sheet.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final WalletRepository _walletRepo = WalletRepository();
  WalletSummary? _summary;
  bool _loading = true;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _loadWallet();
  }

  Future<void> _loadWallet() async {
    setState(() {
      _loading = true;
      _errorText = null;
    });
    try {
      final summary = await _walletRepo.getWallet();
      if (!mounted) return;
      setState(() => _summary = summary);
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      setState(() => _errorText = err.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openAddCredits() {
    showSunvineSheet<void>(
      context: context,
      transparent: true,
      builder: (_) => AddCreditsSheet(
        onAdded: (amountRupees) async {
          try {
            final order = await _walletRepo.createTopupOrder(
              (amountRupees * 100).round(),
            );
            if (!mounted) return;
            if (order.provider == 'mock') {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (dCtx) => AlertDialog(
                  title: const Text('Dev Mock Checkout'),
                  content: Text(
                    'Order ${order.gatewayOrderId}\nAmount: ₹${(order.amountPaise / 100).toStringAsFixed(2)}',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dCtx).pop(false),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.of(dCtx).pop(true),
                      child: const Text('Simulate Paid Webhook'),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await _walletRepo.completeMockTopup(order.gatewayOrderId);
              }
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Order ${order.gatewayOrderId} created. Awaiting gateway webhook.',
                  ),
                ),
              );
            }
            await _loadWallet();
          } on SunvineApiException catch (err) {
            if (!mounted) return;
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(err.message)));
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final available = _summary?.availableRupees ?? 0;
    final held = _summary?.heldRupees ?? 0;
    final txs = _summary?.transactions ?? const [];

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadWallet,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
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
                      'Sunvine Prepaid Wallet',
                      style: TextStyle(color: Colors.white, fontSize: 15),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '₹ ${available.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              held > 0
                                  ? 'Available • Held: ₹${held.toStringAsFixed(2)}'
                                  : 'Available Balance',
                              style: const TextStyle(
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
                      if (_errorText != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            _errorText!,
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        ),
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
                      const SizedBox(height: 16),
                      if (_loading)
                        const Center(child: CircularProgressIndicator())
                      else if (txs.isEmpty)
                        const Center(
                          child: EmptyStateView(
                            icon: Icons.account_balance_wallet_outlined,
                            title: 'No payment history found',
                            subtitle: 'Top up your wallet to view charging & credit transactions.',
                          ),
                        )
                      else
                        ...txs.map(
                          (tx) => Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: SunvineColors.subtle,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: SunvineColors.border),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  tx.amountPaise >= 0
                                      ? Icons.arrow_downward_rounded
                                      : Icons.bolt_rounded,
                                  color: tx.amountPaise >= 0
                                      ? SunvineColors.success
                                      : SunvineColors.navy,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    tx.entryType,
                                    style: const TextStyle(
                                      color: SunvineColors.navy,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${tx.amountPaise >= 0 ? '+' : ''}₹${(tx.amountPaise / 100).toStringAsFixed(2)}',
                                  style: TextStyle(
                                    color: tx.amountPaise >= 0
                                        ? SunvineColors.success
                                        : SunvineColors.navy,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
