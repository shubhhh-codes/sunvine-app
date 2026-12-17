import 'package:flutter_test/flutter_test.dart';

import '../tool/src/source_policy.dart';
import '../tool/src/source_snapshot.dart';

void main() {
  test('rejects staged private filenames but permits public examples', () {
    for (final path in [
      '.env',
      '.env.production',
      'android/key.properties',
      'config/production.json',
      'keys/release.jks',
      'service-account.json',
    ]) {
      expect(inspectPath(path), isNotEmpty, reason: path);
    }
    expect(inspectPath('config/development.example.json'), isEmpty);
    expect(inspectPath('.env.example'), isEmpty);
  });

  test('enforces the code line boundary without limiting documentation', () {
    final text = List.filled(301, 'content').join('\n');
    expect(
      inspectSource(SourceSnapshot(path: 'lib/large.dart', content: text)),
      isNotEmpty,
    );
    expect(
      inspectSource(SourceSnapshot(path: 'docs/large.md', content: text)),
      isEmpty,
    );
  });

  test(
    'detects empty and comment-only catches but permits explicit failures',
    () {
      final cases = [
        ['try { action(); }', 'catch (error)', '{ }'].join(' '),
        ['try { action(); }', 'catch (error)', '{ /* hidden */ }'].join(' '),
      ];
      for (final text in cases) {
        expect(
          inspectSource(SourceSnapshot(path: 'lib/a.dart', content: text)),
          isNotEmpty,
        );
      }
      expect(
        inspectSource(
          const SourceSnapshot(
            path: 'lib/a.dart',
            content: 'try { action(); } catch (error) { rethrow; }',
          ),
        ),
        isEmpty,
      );
    },
  );

  test('redacts detected credential values in diagnostics', () {
    final credential = ['AK', 'IA', 'ABCDEFGHIJKLMNOP'].join();
    final findings = inspectSource(
      SourceSnapshot(
        path: 'lib/unsafe.dart',
        content: 'final key = "$credential";',
      ),
    );
    expect(findings, isNotEmpty);
    expect(findings.join(), isNot(contains(credential)));
  });
}
