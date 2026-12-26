class ApiConfig {
  const ApiConfig({required this.baseUrl});

  final Uri baseUrl;

  static ApiConfig fromEnvironment() {
    const appEnv = String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'development',
    );
    const raw = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: appEnv == 'development' ? 'http://127.0.0.1:3000' : '',
    );
    return parse(raw, requireHttps: appEnv == 'production');
  }

  static ApiConfig parse(String raw, {bool requireHttps = false}) {
    final trimmed = raw.trim();
    final uri = Uri.tryParse(trimmed);
    if (trimmed.isEmpty ||
        uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      throw ArgumentError.value(
        raw,
        'API_BASE_URL',
        'Must be a valid http or https URL.',
      );
    }
    final isLocalHost =
        uri.host == '127.0.0.1' ||
        uri.host == 'localhost' ||
        uri.host == '10.0.2.2';
    if (requireHttps && !isLocalHost && uri.scheme != 'https') {
      throw ArgumentError.value(
        raw,
        'API_BASE_URL',
        'Production API_BASE_URL must use https://.',
      );
    }
    return ApiConfig(baseUrl: uri);
  }
}
