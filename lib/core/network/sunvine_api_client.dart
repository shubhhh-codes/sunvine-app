import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../app/config/api_config.dart';
import '../../features/auth/data/auth_session_store.dart';

class SunvineApiException implements Exception {
  const SunvineApiException({
    required this.code,
    required this.statusCode,
    required this.message,
  });

  final String code;
  final int statusCode;
  final String message;

  @override
  String toString() => 'SunvineApiException($statusCode, $code): $message';
}

class SunvineApiClient {
  SunvineApiClient({ApiConfig? config, AuthSessionStore? sessionStore})
    : _config = config ?? ApiConfig.fromEnvironment(),
      _sessionStore = sessionStore ?? const AuthSessionStore();

  static const Duration _requestTimeout = Duration(seconds: 25);

  final ApiConfig _config;
  final AuthSessionStore _sessionStore;

  Future<Map<String, dynamic>> getJson(String path) async {
    return _request('GET', path);
  }

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    return _request('POST', path, body: body);
  }

  Future<Map<String, dynamic>> patchJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    return _request('PATCH', path, body: body);
  }

  Future<Map<String, dynamic>> deleteJson(String path) async {
    return _request('DELETE', path);
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final uri = _config.baseUrl.resolve(path);
      final req = await client.openUrl(method, uri);
      req.headers.contentType = ContentType.json;
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');

      final token = await _sessionStore.readToken();
      if (token != null && token.isNotEmpty) {
        req.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }

      if (body != null) {
        req.write(jsonEncode(body));
      }

      final res = await req.close().timeout(_requestTimeout);
      final rawBody = await res
          .transform(utf8.decoder)
          .join()
          .timeout(_requestTimeout);
      final decoded = rawBody.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(rawBody) as Map<String, dynamic>;

      if (res.statusCode >= 200 && res.statusCode < 300) {
        return decoded;
      }

      final errObj = decoded['error'];
      if (errObj is Map<String, dynamic>) {
        throw SunvineApiException(
          code: errObj['code']?.toString() ?? 'API_ERROR',
          statusCode: res.statusCode,
          message: errObj['message']?.toString() ?? 'Request failed',
        );
      }

      throw SunvineApiException(
        code: 'HTTP_${res.statusCode}',
        statusCode: res.statusCode,
        message: 'Request failed with status ${res.statusCode}',
      );
    } on TimeoutException {
      throw const SunvineApiException(
        code: 'REQUEST_TIMEOUT',
        statusCode: 0,
        message: 'Request timed out. Please try again.',
      );
    } on SocketException catch (err) {
      throw SunvineApiException(
        code: 'NETWORK_UNREACHABLE',
        statusCode: 0,
        message: 'Cannot reach backend at ${_config.baseUrl}: ${err.message}',
      );
    } finally {
      client.close();
    }
  }
}
