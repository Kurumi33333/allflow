import 'dart:io';

final _uiLiteralPatterns = <_PatternCheck>[
  _PatternCheck('Text', RegExp(r"Text\(\s*'([^']*[A-Za-z][^']*)'")),
  _PatternCheck('Text', RegExp(r'Text\(\s*"([^\"]*[A-Za-z][^\"]*)"')),
  _PatternCheck('hintText', RegExp(r"hintText:\s*'([^']*[A-Za-z][^']*)'")),
  _PatternCheck('hintText', RegExp(r'hintText:\s*"([^\"]*[A-Za-z][^\"]*)"')),
  _PatternCheck('labelText', RegExp(r"labelText:\s*'([^']*[A-Za-z][^']*)'")),
  _PatternCheck('labelText', RegExp(r'labelText:\s*"([^\"]*[A-Za-z][^\"]*)"')),
  _PatternCheck(
      'SnackBar', RegExp(r"SnackBar\([^\n]*Text\(\s*'([^']*[A-Za-z][^']*)'")),
  _PatternCheck(
      'SnackBar', RegExp(r'SnackBar\([^\n]*Text\(\s*"([^\"]*[A-Za-z][^\"]*)"')),
];

final _rawErrorPatterns = <RegExp>[
  RegExp(r'AuthException\.message'),
  RegExp(r'error\.toString\(\)'),
];

final _whitelistContains = <String>[
  'CampusTodo',
  'AR',
  'QQ',
  'WeChat',
  'DeepSeek',
  'UI/UX',
  'CS101',
  '@university.edu',
  'Li Wei',
  'Sarah J.',
  'DateTime.now',
  'MaterialPageRoute',
  'debugPrint',
];

void main() {
  final root = Directory.current;
  final pageFiles = root
      .listSync(recursive: true)
      .whereType<File>()
      .where(
          (file) => file.path.replaceAll('\\', '/').contains('/lib/features/'))
      .where((file) =>
          file.path.replaceAll('\\', '/').contains('/presentation/pages/'))
      .where((file) => file.path.endsWith('.dart'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  final findings = <String>[];

  for (final file in pageFiles) {
    final lines = file.readAsLinesSync();
    for (var index = 0; index < lines.length; index++) {
      final line = lines[index];
      if (_shouldSkipLine(line)) {
        continue;
      }

      for (final check in _uiLiteralPatterns) {
        final match = check.pattern.firstMatch(line);
        if (match == null) {
          continue;
        }

        final value = match.group(1)!;
        if (_isWhitelisted(value)) {
          continue;
        }

        findings.add('${file.path}:${index + 1} 发现疑似硬编码英文 UI 文案 [$value]');
      }

      for (final pattern in _rawErrorPatterns) {
        if (pattern.hasMatch(line)) {
          findings.add('${file.path}:${index + 1} 发现原始异常直出风险 [$line]');
        }
      }
    }
  }

  if (findings.isEmpty) {
    stdout.writeln('L10N audit passed.');
    return;
  }

  stderr.writeln('L10N audit failed:');
  for (final finding in findings) {
    stderr.writeln(' - $finding');
  }
  exitCode = 1;
}

bool _shouldSkipLine(String line) {
  final trimmed = line.trim();
  return trimmed.startsWith('//') ||
      trimmed.startsWith('import ') ||
      trimmed.startsWith('export ') ||
      trimmed.startsWith('part ') ||
      trimmed.contains('l10n.');
}

bool _isWhitelisted(String value) {
  return _whitelistContains.any(value.contains);
}

class _PatternCheck {
  const _PatternCheck(this.label, this.pattern);

  final String label;
  final RegExp pattern;
}
