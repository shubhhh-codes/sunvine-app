import 'dart:io';

Future<ProcessResult> capture(String command, List<String> arguments) async {
  final result = await Process.run(
    command,
    arguments,
    runInShell:
        Platform.isWindows && (command == 'dart' || command == 'flutter'),
  );
  if (result.exitCode != 0) {
    throw ProcessException(
      command,
      arguments,
      '${result.stdout}\n${result.stderr}',
      result.exitCode,
    );
  }
  return result;
}

Future<void> run(String command, List<String> arguments) async {
  stdout.writeln('> $command ${arguments.join(' ')}');
  final process = await Process.start(
    command,
    arguments,
    mode: ProcessStartMode.inheritStdio,
    runInShell:
        Platform.isWindows && (command == 'dart' || command == 'flutter'),
  );
  final status = await process.exitCode;
  if (status != 0) {
    throw ProcessException(command, arguments, 'Check failed.', status);
  }
}
