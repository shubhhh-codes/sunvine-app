import 'dart:io';

import 'process_runner.dart';
import 'source_snapshot.dart';

Future<void> formatSources({required bool write}) async {
  final directories = [
    'lib',
    'test',
    'tool',
    'integration_test',
  ].where((path) => Directory(path).existsSync()).toList();
  await run('dart', [
    'format',
    if (!write) ...['--output=none', '--set-exit-if-changed'],
    ...directories,
  ]);
}

Future<void> requireStagedSourceMatchesWorkspace() async {
  final staged = (await sourcePaths(SourceScope.staged)).toSet();
  final result = await capture('git', ['diff', '--name-only', '-z']);
  final changed = (result.stdout as String)
      .split('\u0000')
      .where(staged.contains)
      .toList();
  if (changed.isNotEmpty) {
    throw StateError(
      'Staged paths differ from the working tree after formatting. '
      'Review and deliberately restage before retrying:\n${changed.join('\n')}',
    );
  }
}
