class ApiConfig {
  const ApiConfig({required this.baseUrl});

  final Uri baseUrl;

  static ApiConfig fromEnvironment() {
    const raw = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://127.0.0.1:3000',
    );
    return parse(raw);
  }

  static ApiConfig parse(String raw) {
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
    return ApiConfig(baseUrl: uri);
  }
}
