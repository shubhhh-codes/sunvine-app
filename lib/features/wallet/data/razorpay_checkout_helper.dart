import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayCheckoutHelper {
  RazorpayCheckoutHelper({
    required this.onSuccess,
    required this.onError,
    this.onExternalWallet,
  }) {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  final Razorpay _razorpay = Razorpay();
  final void Function(String orderId, String paymentId, String signature)
  onSuccess;
  final void Function(String message) onError;
  final void Function(String walletName)? onExternalWallet;
  String _pendingOrderId = '';
  bool _isOpen = false;

  bool get isOpen => _isOpen;

  void open({
    required String keyId,
    required int amountPaise,
    required String orderId,
    String? contact,
    String? email,
  }) {
    if (_isOpen) return;
    _isOpen = true;
    _pendingOrderId = orderId;
    final cleanDigits = (contact ?? '').replaceAll(RegExp(r'\D'), '');
    final resolvedEmail = (email != null && email.isNotEmpty)
        ? email
        : (cleanDigits.isNotEmpty ? '$cleanDigits@sunvine.in' : null);
    try {
      _razorpay.open({
        'key': keyId,
        'amount': amountPaise,
        'currency': 'INR',
        'order_id': orderId,
        'name': 'Sunvine EV',
        'description': 'Prepaid Wallet Top-up',
        if ((contact != null && contact.isNotEmpty) || resolvedEmail != null)
          'prefill': {
            if (contact != null && contact.isNotEmpty) 'contact': contact,
            'email': ?resolvedEmail,
          },
      });
    } catch (err) {
      _isOpen = false;
      onError('Unable to open payment checkout: $err');
    }
  }

  void _handleSuccess(PaymentSuccessResponse response) {
    _isOpen = false;
    final orderId = response.orderId ?? _pendingOrderId;
    final paymentId = response.paymentId ?? '';
    final signature = response.signature ?? '';
    if (orderId.isEmpty || paymentId.isEmpty || signature.isEmpty) {
      onError('Incomplete Razorpay payment response.');
      return;
    }
    onSuccess(orderId, paymentId, signature);
  }

  void _handleError(PaymentFailureResponse response) {
    _isOpen = false;
    onError(response.message ?? 'Payment cancelled or failed.');
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _isOpen = false;
    final walletName = response.walletName ?? 'External Wallet';
    if (onExternalWallet != null) {
      onExternalWallet!(walletName);
    } else {
      onError('Continue payment in $walletName.');
    }
  }

  void dispose() {
    _isOpen = false;
    _razorpay.clear();
  }
}
