enum AppEnvironment {
  development,
  staging,
  production;

  static AppEnvironment parse(String value) {
    for (final environment in values) {
      if (environment.name == value) {
        return environment;
      }
    }
    throw ArgumentError.value(
      value,
      'APP_ENV',
      'Explicitly select development, staging, or production.',
    );
  }
}
