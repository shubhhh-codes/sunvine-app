import 'dart:io';

import 'source_policy.dart';
import 'source_snapshot.dart';

Future<void> checkPolicies(SourceScope scope) async {
  final findings = <String>[];
  final paths = await sourcePaths(scope);
  for (final path in paths) {
    findings.addAll(inspectPath(path));
    if (!isInspectableText(path)) continue;
    if (scope != SourceScope.staged && !File(path).existsSync()) continue;
    final content = await sourceContent(path, scope);
    findings.addAll(
      inspectSource(SourceSnapshot(path: path, content: content)),
    );
  }
  if (findings.isNotEmpty) {
    throw StateError(findings.join('\n'));
  }
  stdout.writeln(
    'Source policies passed (${paths.length} paths, ${scope.name}).',
  );
}
