import 'package:razorpay_flutter/razorpay_flutter.dart';

class RazorpayCheckoutHelper {
  RazorpayCheckoutHelper({required this.onSuccess, required this.onError}) {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
  }

  final Razorpay _razorpay = Razorpay();
  final void Function(String orderId, String paymentId, String signature)
  onSuccess;
  final void Function(String message) onError;
  String _pendingOrderId = '';

  void open({
    required String keyId,
    required int amountPaise,
    required String orderId,
    String? contact,
    String? email,
  }) {
    _pendingOrderId = orderId;
    final cleanDigits = (contact ?? '').replaceAll(RegExp(r'\D'), '');
    final resolvedEmail = (email != null && email.isNotEmpty)
        ? email
        : (cleanDigits.isNotEmpty ? '$cleanDigits@sunvine.in' : null);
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
  }

  void _handleSuccess(PaymentSuccessResponse response) {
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
    onError(response.message ?? 'Payment cancelled or failed.');
  }

  void dispose() {
    _razorpay.clear();
  }
}
