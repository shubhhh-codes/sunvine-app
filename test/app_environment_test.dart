import 'package:flutter_test/flutter_test.dart';

import 'package:sunvine_ev/app/config/app_environment.dart';

void main() {
  test('accepts each explicit supported environment', () {
    for (final environment in AppEnvironment.values) {
      expect(AppEnvironment.parse(environment.name), environment);
    }
  });

  test('rejects absent, misspelled, and ambiguous environment values', () {
    for (final value in ['', 'dev', 'Production', ' staging ']) {
      expect(() => AppEnvironment.parse(value), throwsArgumentError);
    }
  });
}
