import 'dart:convert';
import 'dart:io';

import 'src/process_runner.dart';

Future<void> main() async {
  final root = await capture('git', ['rev-parse', '--show-toplevel']);
  Directory.current = (root.stdout as String).trim();
  final sdk = jsonDecode(
    File('tool/sdk_versions.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final versionResult = await capture('flutter', ['--version', '--machine']);
  final version =
      jsonDecode(versionResult.stdout as String) as Map<String, dynamic>;
  if (version['frameworkVersion'] != sdk['flutter'] ||
      version['dartSdkVersion'] != sdk['dart']) {
    throw StateError(
      'SDK mismatch. Expected Flutter ${sdk['flutter']} / Dart ${sdk['dart']}; '
      'got ${version['frameworkVersion']} / ${version['dartSdkVersion']}.',
    );
  }
  final hooks =
      await capture('git', [
        'config',
        '--local',
        '--get',
        'core.hooksPath',
      ]).then(
        (result) => (result.stdout as String).trim(),
        onError: (Object error) {
          if (error is ProcessException && error.errorCode == 1) return '';
          throw error;
        },
      );
  if (hooks.isNotEmpty && hooks != '.githooks') {
    throw StateError('An existing local hook path is configured: $hooks');
  }
  await run('git', ['config', '--local', 'core.hooksPath', '.githooks']);
  await run('flutter', ['pub', 'get']);
  stdout.writeln('SDK verified; repository-local Git hooks installed.');
}
