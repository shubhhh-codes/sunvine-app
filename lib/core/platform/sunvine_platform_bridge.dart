import 'package:flutter/services.dart';

class SunvinePlatformBridge {
  static const MethodChannel _channel = MethodChannel(
    'com.sunvine.ev/platform',
  );

  static String? parseChargeDeepLinkCode(String? rawUri) {
    if (rawUri == null || rawUri.trim().isEmpty) return null;
    final uri = Uri.tryParse(rawUri.trim());
    if (uri == null) return null;

    final isCustomScheme = uri.scheme == 'sunvine' && uri.host == 'charge';
    final isHttpsScheme =
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host == 'sunvine.in' &&
        (uri.path == '/charge' || uri.path.startsWith('/charge/'));
    if (!isCustomScheme && !isHttpsScheme) return null;

    final queryCode = uri.queryParameters['code']?.trim();
    if (queryCode != null && queryCode.isNotEmpty) return queryCode;

    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (isCustomScheme && segments.isNotEmpty) return segments.first.trim();
    if (isHttpsScheme && segments.length >= 2 && segments.first == 'charge') {
      return segments[1].trim();
    }
    return null;
  }

  static Future<String?> getInitialChargeCode() async {
    try {
      final raw = await _channel.invokeMethod<String>('getInitialDeepLink');
      return parseChargeDeepLinkCode(raw);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  static void setDeepLinkListener(void Function(String code) onCode) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onDeepLink') {
        final code = parseChargeDeepLinkCode(call.arguments as String?);
        if (code != null) onCode(code);
      }
    });
  }

  static Future<bool> openExternalUrl(String url) async {
    try {
      final ok = await _channel.invokeMethod<bool>('openExternalUrl', {
        'url': url,
      });
      return ok ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<bool> shareText(String title, String text) async {
    try {
      final ok = await _channel.invokeMethod<bool>('shareText', {
        'title': title,
        'text': text,
      });
      return ok ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<bool> printHtml(String jobName, String html) async {
    try {
      final ok = await _channel.invokeMethod<bool>('printHtml', {
        'jobName': jobName,
        'html': html,
      });
      return ok ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
