import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthSessionStore {
  const AuthSessionStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const _loggedInKey = 'sunvine.auth.logged_in';
  static const _phoneKey = 'sunvine.auth.phone';

  final FlutterSecureStorage _storage;

  Future<bool> isLoggedIn() async {
    final value = await _storage.read(key: _loggedInKey);
    return value == 'true';
  }

  Future<void> markLoggedIn(String phoneNumber) async {
    await _storage.write(key: _loggedInKey, value: 'true');
    if (phoneNumber.isNotEmpty) {
      await _storage.write(key: _phoneKey, value: phoneNumber);
    }
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _loggedInKey);
    await _storage.delete(key: _phoneKey);
  }
}
