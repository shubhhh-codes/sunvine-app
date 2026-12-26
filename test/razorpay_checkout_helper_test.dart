import 'package:flutter_test/flutter_test.dart';
import 'package:sunvine_ev/features/wallet/data/razorpay_checkout_helper.dart';

void main() {
  group('RazorpayCheckoutHelper.buildOptions', () {
    test('sends normalized Indian contact without fabricating an email', () {
      final options = RazorpayCheckoutHelper.buildOptions(
        keyId: 'rzp_test_example',
        amountPaise: 100000,
        orderId: 'order_123',
        contact: '9876543210',
      );

      final prefill = options['prefill'] as Map<String, Object>;
      expect(prefill['contact'], '+919876543210');
      expect(prefill.containsKey('email'), isFalse);
      expect(options.containsKey('readonly'), isFalse);
    });

    test('sets readonly fields only when explicitly enabled', () {
      final options = RazorpayCheckoutHelper.buildOptions(
        keyId: 'rzp_test_example',
        amountPaise: 100000,
        orderId: 'order_124',
        contact: '9876543210',
        readonlyContact: true,
      );

      final readonly = options['readonly'] as Map<String, Object>;
      expect(readonly['contact'], isTrue);
      expect(readonly.containsKey('email'), isFalse);
    });

    test('normalizes 12-digit and spaced Indian numbers', () {
      expect(
        RazorpayCheckoutHelper.normalizeContact('919876543210'),
        '+919876543210',
      );
      expect(
        RazorpayCheckoutHelper.normalizeContact('+91 98765 43210'),
        '+919876543210',
      );
    });

    test('includes email only when explicitly supplied', () {
      final options = RazorpayCheckoutHelper.buildOptions(
        keyId: 'rzp_test_example',
        amountPaise: 50000,
        orderId: 'order_456',
        contact: '+919123456789',
        email: '  driver@example.com  ',
      );

      final prefill = options['prefill'] as Map<String, Object>;
      expect(prefill['contact'], '+919123456789');
      expect(prefill['email'], 'driver@example.com');
      expect(options.containsKey('readonly'), isFalse);
    });

    test('omits prefill when contact and email are blank', () {
      final options = RazorpayCheckoutHelper.buildOptions(
        keyId: 'rzp_test_example',
        amountPaise: 50000,
        orderId: 'order_789',
        contact: '   ',
        email: '',
      );

      expect(options.containsKey('prefill'), isFalse);
      expect(options.containsKey('readonly'), isFalse);
    });
  });
}
