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

  /// Optional global handler invoked when an authenticated request gets 401.
  static Future<void> Function()? onUnauthorized;

  static final HttpClient _sharedClient = HttpClient()
    ..connectionTimeout = const Duration(seconds: 10);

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
    try {
      final uri = _config.baseUrl.resolve(path);
      final req = await _sharedClient.openUrl(method, uri);
      req.headers.contentType = ContentType.json;
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');

      final token = await _sessionStore.readToken();
      final hadToken = token != null && token.isNotEmpty;
      if (hadToken) {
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
      final decoded = _decodeJsonMap(rawBody);

      if (res.statusCode >= 200 && res.statusCode < 300) {
        return decoded ?? <String, dynamic>{};
      }

      if (res.statusCode == 401 && hadToken && onUnauthorized != null) {
        unawaited(onUnauthorized!());
      }

      final errObj = decoded?['error'];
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
    } on FormatException {
      throw const SunvineApiException(
        code: 'INVALID_RESPONSE',
        statusCode: 502,
        message: 'Server returned an unexpected response.',
      );
    }
  }

  Map<String, dynamic>? _decodeJsonMap(String rawBody) {
    if (rawBody.trim().isEmpty) return <String, dynamic>{};
    try {
      final parsed = jsonDecode(rawBody);
      if (parsed is Map<String, dynamic>) return parsed;
      return null;
    } on FormatException {
      return null;
    }
  }
}
