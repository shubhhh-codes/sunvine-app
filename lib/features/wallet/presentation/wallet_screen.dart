import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/network/sunvine_api_client.dart';
import '../../../shared/widgets/sunvine_widgets.dart';
import '../../auth/data/auth_session_store.dart';
import '../../support/data/profile_repository.dart';
import '../../support/presentation/miles_membership_screen.dart';
import '../data/razorpay_checkout_helper.dart';
import '../data/wallet_repository.dart';
import 'add_credits_sheet.dart';
import 'wallet_header.dart';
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
  Future<void>? _inFlightLoad;
  bool _loading = true;
  bool _topupBusy = false;
  bool _sheetOpen = false;
  String? _verifyingOrderId;
  String? _errorText;
  VoidCallback? _pendingCheckout;

  @override
  void initState() {
    super.initState();
    _checkout = RazorpayCheckoutHelper(
      onSuccess: _verifyRazorpaySuccess,
      onError: (msg) {
        if (!mounted) return;
        setState(() => _topupBusy = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      },
      onExternalWallet: (walletName) {
        if (!mounted) return;
        setState(() => _topupBusy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Continue payment in $walletName.')),
        );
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
    if (_verifyingOrderId == orderId) return;
    _verifyingOrderId = orderId;
    if (mounted) setState(() => _topupBusy = true);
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
    } finally {
      _verifyingOrderId = null;
      if (mounted) setState(() => _topupBusy = false);
    }
  }

  Future<void> _loadWallet() {
    final existing = _inFlightLoad;
    if (existing != null) return existing;
    final future = _doLoadWallet().whenComplete(() {
      _inFlightLoad = null;
    });
    _inFlightLoad = future;
    return future;
  }

  Future<void> _doLoadWallet() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _errorText = null;
      });
    }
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

  Future<void> _openAddCredits() async {
    if (_topupBusy || _sheetOpen) return;
    _sheetOpen = true;
    _pendingCheckout = null;
    try {
      await showSunvineSheet<void>(
        context: context,
        transparent: true,
        builder: (_) => AddCreditsSheet(onAdded: _startTopup),
      );
    } finally {
      _sheetOpen = false;
    }
    final launch = _pendingCheckout;
    _pendingCheckout = null;
    if (launch != null && mounted) {
      await Future<void>.delayed(const Duration(milliseconds: 220));
      if (mounted) launch();
    }
  }

  Future<bool> _startTopup(double amountRupees) async {
    if (_topupBusy) return false;
    setState(() => _topupBusy = true);
    var keepBusyForGateway = false;
    try {
      final order = await _walletRepo.createTopupOrder(
        (amountRupees * 100).round(),
      );
      if (!mounted) return true;
      if (order.provider == 'razorpay' && (order.keyId?.isNotEmpty ?? false)) {
        var phone = await const AuthSessionStore().readPhone();
        if (phone == null || phone.trim().isEmpty) {
          try {
            final snap = await ProfileRepository().getProfile();
            phone = snap.user.phone;
          } on SunvineApiException {
            // Fall through; explicit message below handles missing phone.
          }
        }
        if (!mounted) return true;
        if (phone == null || phone.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Mobile number is missing in your profile. Please re-login.',
              ),
            ),
          );
          return false;
        }
        keepBusyForGateway = true;
        final resolvedPhone = phone;
        _pendingCheckout = () => _checkout.open(
          keyId: order.keyId!,
          amountPaise: order.amountPaise,
          orderId: order.gatewayOrderId,
          contact: resolvedPhone,
        );
        return true;
      }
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
      return true;
    } on SunvineApiException catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(err.message)));
      }
      return false;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to start wallet top-up.')),
        );
      }
      return false;
    } finally {
      if (!keepBusyForGateway && mounted) {
        setState(() => _topupBusy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
              WalletHeader(
                availableRupees: available,
                heldRupees: held,
                topupBusy: _topupBusy,
                onAddCredits: _openAddCredits,
              ),
              if (_topupBusy) const LinearProgressIndicator(minHeight: 2),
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
