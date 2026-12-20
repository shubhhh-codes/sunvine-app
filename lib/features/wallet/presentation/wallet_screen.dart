import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/network/sunvine_api_client.dart';
import '../../../shared/widgets/sunvine_widgets.dart';
import '../../auth/data/auth_session_store.dart';
import '../../support/presentation/miles_membership_screen.dart';
import '../data/razorpay_checkout_helper.dart';
import '../data/wallet_repository.dart';
import 'add_credits_sheet.dart';
import 'wallet_ledger_list.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final WalletRepository _walletRepo = WalletRepository();
  late final RazorpayCheckoutHelper _checkout;
  WalletSummary? _summary;
  bool _loading = true;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _checkout = RazorpayCheckoutHelper(
      onSuccess: _verifyRazorpaySuccess,
      onError: (msg) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      },
    );
    _loadWallet();
  }

  @override
  void dispose() {
    _checkout.dispose();
    super.dispose();
  }

  Future<void> _verifyRazorpaySuccess(
    String orderId,
    String paymentId,
    String signature,
  ) async {
    try {
      await _walletRepo.verifyRazorpayTopup(
        gatewayOrderId: orderId,
        gatewayPaymentId: paymentId,
        razorpaySignature: signature,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Wallet topped up successfully.')),
      );
      await _loadWallet();
    } on SunvineApiException catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(err.message)));
    }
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
            if (order.provider == 'razorpay' &&
                (order.keyId?.isNotEmpty ?? false)) {
              final phone = await const AuthSessionStore().readPhone();
              _checkout.open(
                keyId: order.keyId!,
                amountPaise: order.amountPaise,
                orderId: order.gatewayOrderId,
                contact: phone,
              );
              return;
            } else if (order.provider == 'mock') {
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
                      Text(
                        'Sunvine Wallet Activity',
                        style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white
                              : SunvineColors.navy,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      WalletLedgerList(loading: _loading, transactions: txs),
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
