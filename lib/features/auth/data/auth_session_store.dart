import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthSessionStore {
  const AuthSessionStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _loggedInKey = 'sunvine.auth.logged_in';
  static const _phoneKey = 'sunvine.auth.phone';
  static const _tokenKey = 'sunvine.auth.jwt';

  final FlutterSecureStorage _storage;

  Future<bool> isLoggedIn() async {
    final value = await _storage.read(key: _loggedInKey);
    final token = await _storage.read(key: _tokenKey);
    return value == 'true' && token != null && token.isNotEmpty;
  }

  Future<String?> readToken() async {
    return _storage.read(key: _tokenKey);
  }

  Future<String?> readPhone() async {
    return _storage.read(key: _phoneKey);
  }

  Future<void> markLoggedIn(String phoneNumber, {String? token}) async {
    await _storage.write(key: _loggedInKey, value: 'true');
    if (phoneNumber.isNotEmpty) {
      await _storage.write(key: _phoneKey, value: phoneNumber);
    }
    if (token != null && token.isNotEmpty) {
      await _storage.write(key: _tokenKey, value: token);
    }
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _loggedInKey);
    await _storage.delete(key: _phoneKey);
    await _storage.delete(key: _tokenKey);
  }
}
