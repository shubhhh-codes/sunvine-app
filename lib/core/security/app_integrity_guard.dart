import 'dart:io';

import 'package:flutter/services.dart';

class IntegrityCheckResult {
  const IntegrityCheckResult({required this.allowed, this.reason});

  final bool allowed;
  final String? reason;
}

class AppIntegrityGuard {
  static const MethodChannel _channel = MethodChannel(
    'com.sunvine.ev/integrity',
  );

  static Future<IntegrityCheckResult> verify() async {
    if (!Platform.isAndroid) {
      return const IntegrityCheckResult(allowed: true);
    }
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>('check');
      if (res == null) {
        return const IntegrityCheckResult(allowed: true);
      }
      final isCloned = res['isCloned'] == true;
      final reason = res['reason']?.toString();
      return IntegrityCheckResult(allowed: !isCloned, reason: reason);
    } on MissingPluginException {
      // Allows widget/unit tests to run without Android host channel.
      return const IntegrityCheckResult(allowed: true);
    }
  }
}
