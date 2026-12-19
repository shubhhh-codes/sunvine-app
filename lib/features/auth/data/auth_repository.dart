import '../../../core/network/sunvine_api_client.dart';
import 'auth_session_store.dart';

class OtpRequestResult {
  const OtpRequestResult({required this.sent, this.devOtp});

  final bool sent;
  final String? devOtp;
}

class AuthRepository {
  AuthRepository({SunvineApiClient? apiClient, AuthSessionStore? sessionStore})
    : _api = apiClient ?? SunvineApiClient(),
      _sessionStore = sessionStore ?? const AuthSessionStore();

  final SunvineApiClient _api;
  final AuthSessionStore _sessionStore;

  static String normalizeIndianPhone(String raw) {
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 10) return '+91$digits';
    if (digits.startsWith('91') && digits.length == 12) return '+$digits';
    return raw.trim();
  }

  Future<OtpRequestResult> requestOtp(String rawPhone) async {
    final phone = normalizeIndianPhone(rawPhone);
    final res = await _api.postJson('/v1/auth/otp/request', {'phone': phone});
    return OtpRequestResult(
      sent: res['sent'] == true,
      devOtp: res['devOtp']?.toString(),
    );
  }

  Future<void> verifyOtp(String rawPhone, String otp) async {
    final phone = normalizeIndianPhone(rawPhone);
    final res = await _api.postJson('/v1/auth/otp/verify', {
      'phone': phone,
      'otp': otp.trim(),
    });
    final token = res['token']?.toString();
    if (token == null || token.isEmpty) {
      throw const SunvineApiException(
        code: 'MISSING_TOKEN',
        statusCode: 500,
        message: 'Server did not return an authentication token.',
      );
    }
    await _sessionStore.markLoggedIn(phone, token: token);
  }
}
