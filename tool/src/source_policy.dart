import 'dart:convert';

import 'source_snapshot.dart';

List<String> inspectPath(String path) {
  final name = path.split('/').last.toLowerCase();
  final isExample = name.contains('.example') || name.endsWith('.sample');
  if (isExample) return [];
  final prohibited =
      name == '.env' ||
      name.startsWith('.env.') ||
      name == 'google-services.json' ||
      name == 'googleservice-info.plist' ||
      name == 'key.properties' ||
      RegExp(r'\.(jks|keystore|p12|pfx|pem|key)$').hasMatch(name) ||
      RegExp(r'service[-_]account.*\.json$').hasMatch(name) ||
      path.startsWith('config/') && name.endsWith('.json');
  return prohibited
      ? ['$path: private configuration/key file is not allowed.']
      : [];
}

List<String> inspectSource(SourceSnapshot source) {
  final findings = <String>[];
  final text = source.content;
  final lines = const LineSplitter().convert(text).length;
  if (isCode(source.path) && lines > 300) {
    findings.add(
      '${source.path}: $lines lines exceeds the 300-line code limit.',
    );
  }
  final emptyCatch = RegExp(
    r'\bcatch\s*(?:\([^)]*\))?\s*\{(?:\s|//[^\n]*|/\*[\s\S]*?\*/)*\}',
  );
  if (isCode(source.path) && emptyCatch.hasMatch(text)) {
    findings.add('${source.path}: empty catch block detected.');
  }
  final secretPatterns = <RegExp>[
    RegExp(
      r'-----BEGIN (?:RSA |EC |OPENSSH |DSA |ENCRYPTED )?PRIVATE KEY-----',
    ),
    RegExp(r'\b(?:AKIA|ASIA)[A-Z0-9]{16}\b'),
    RegExp(r'\bgh[pousr]_[A-Za-z0-9]{36,}\b'),
    RegExp(r'\bgithub_pat_[A-Za-z0-9_]{40,}\b'),
    RegExp(r'"private_key"\s*:\s*"[^"\r\n]+'),
  ];
  if (secretPatterns.any((pattern) => pattern.hasMatch(text))) {
    findings.add(
      '${source.path}: possible private credential; value redacted.',
    );
  }
  return findings;
}
