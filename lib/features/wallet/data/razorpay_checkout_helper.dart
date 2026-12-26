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

  static String? normalizeContact(String? raw) {
    final trimmed = raw?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final digits = trimmed.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) return '+91$digits';
    if (digits.length == 12 && digits.startsWith('91')) return '+$digits';
    return digits.isEmpty ? null : trimmed;
  }

  static Map<String, Object> buildOptions({
    required String keyId,
    required int amountPaise,
    required String orderId,
    String? contact,
    String? email,
    bool readonlyContact = false,
  }) {
    final normalizedContact = normalizeContact(contact);
    final trimmedEmail = email?.trim();
    final hasEmail = trimmedEmail != null && trimmedEmail.isNotEmpty;
    final prefill = <String, Object>{
      'contact': ?normalizedContact,
      if (hasEmail) 'email': trimmedEmail,
    };
    final readonly = <String, Object>{
      if (readonlyContact && normalizedContact != null) 'contact': true,
      if (readonlyContact && hasEmail) 'email': true,
    };
    return {
      'key': keyId,
      'amount': amountPaise,
      'currency': 'INR',
      'order_id': orderId,
      'name': 'Sunvine EV',
      'description': 'Prepaid Wallet Top-up',
      if (prefill.isNotEmpty) 'prefill': prefill,
      if (readonly.isNotEmpty) 'readonly': readonly,
    };
  }

  void open({
    required String keyId,
    required int amountPaise,
    required String orderId,
    String? contact,
    String? email,
    bool readonlyContact = false,
  }) {
    if (_isOpen) return;
    _isOpen = true;
    _pendingOrderId = orderId;
    try {
      _razorpay.open(
        buildOptions(
          keyId: keyId,
          amountPaise: amountPaise,
          orderId: orderId,
          contact: contact,
          email: email,
          readonlyContact: readonlyContact,
        ),
      );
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
