import 'dart:io';

import 'src/format_runner.dart';
import 'src/policy_runner.dart';
import 'src/process_runner.dart';
import 'src/source_snapshot.dart';

Future<void> main(List<String> arguments) async {
  const modes = ['', '--policies', '--format', '--pre-commit', '--pre-push'];
  if (arguments.length > 1 || !modes.contains(arguments.join())) {
    throw ArgumentError(
      'Use one of: ${modes.skip(1).join(', ')}; or no option.',
    );
  }
  final root = await capture('git', ['rev-parse', '--show-toplevel']);
  Directory.current = (root.stdout as String).trim();
  final mode = arguments.join();
  if (mode == '--format') {
    await formatSources(write: true);
    return;
  }
  final scope = switch (mode) {
    '--pre-commit' => SourceScope.staged,
    '--pre-push' => SourceScope.tracked,
    _ => SourceScope.workspace,
  };
  await checkPolicies(scope);
  if (mode == '--policies') return;
  if (mode == '--pre-commit') {
    await run('git', ['diff', '--cached', '--check']);
    await formatSources(write: true);
    await requireStagedSourceMatchesWorkspace();
    await checkPolicies(SourceScope.workspace);
  } else {
    await formatSources(write: false);
  }
  await run('flutter', ['analyze']);
  if (mode != '--pre-commit') {
    await run('flutter', ['test']);
  }
  stdout.writeln('Quality checks passed.');
}
