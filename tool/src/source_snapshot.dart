import 'dart:io';

import 'process_runner.dart';

enum SourceScope { workspace, staged, tracked }

class SourceSnapshot {
  const SourceSnapshot({required this.path, required this.content});

  final String path;
  final String content;
}

Future<List<String>> sourcePaths(SourceScope scope) async {
  final arguments = switch (scope) {
    SourceScope.workspace => [
      'ls-files',
      '--cached',
      '--others',
      '--exclude-standard',
      '-z',
    ],
    SourceScope.staged => [
      'diff',
      '--cached',
      '--name-only',
      '--diff-filter=ACMR',
      '-z',
    ],
    SourceScope.tracked => ['ls-files', '--cached', '-z'],
  };
  final result = await capture('git', arguments);
  return (result.stdout as String)
      .split('\u0000')
      .where((path) => path.isNotEmpty)
      .toSet()
      .toList()
    ..sort();
}

Future<String> sourceContent(String path, SourceScope scope) async {
  if (scope == SourceScope.staged) {
    final result = await capture('git', ['show', ':$path']);
    return result.stdout as String;
  }
  return File(path).readAsString();
}

bool isCode(String path) {
  const extensions = {
    'dart',
    'kt',
    'kts',
    'java',
    'gradle',
    'swift',
    'm',
    'mm',
    'h',
    'hpp',
    'c',
    'cpp',
    'js',
    'jsx',
    'ts',
    'tsx',
    'py',
    'rb',
    'go',
    'rs',
    'sql',
    'sh',
    'ps1',
    'bat',
    'cmd',
  };
  return path.startsWith('.githooks/') && !path.endsWith('.md') ||
      extensions.contains(path.split('.').last.toLowerCase());
}

bool isInspectableText(String path) {
  const extensions = {
    'md',
    'yaml',
    'yml',
    'json',
    'xml',
    'plist',
    'properties',
    'toml',
    'ini',
    'env',
    'txt',
    'pem',
    'key',
    'config',
  };
  return isCode(path) ||
      extensions.contains(path.split('.').last.toLowerCase());
}
