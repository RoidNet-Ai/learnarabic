import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:learnarabic/core/l10n/strings.dart';

/// Turkish is a real language now, not a fallback to English, and no Turkish
/// word lives outside the table.
void main() {
  test('Turkish covers every English key with the same placeholders', () {
    final en = Strings('en');
    final tr = Strings('tr');
    final ph = RegExp(r'\{[a-z]+\}');
    final keys = _enKeys();
    expect(keys, isNotEmpty);
    for (final k in keys) {
      expect(tr.t(k).trim(), isNotEmpty, reason: k);
      expect(
        ph.allMatches(tr.t(k)).map((m) => m.group(0)).toSet(),
        ph.allMatches(en.t(k)).map((m) => m.group(0)).toSet(),
        reason: 'placeholders differ: $k',
      );
    }
  });

  test('no Turkish literal outside the table', () {
    final turkish = RegExp(r'[çğıöşüÇĞİÖŞÜ]');
    final literal = RegExp(r"""(['"])((?:\\.|(?!\1).){2,})\1""");
    final offenders = <String>[];
    for (final f in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final rel = f.path.replaceAll('\\', '/');
      if (rel == 'lib/core/l10n/strings.dart') continue;
      final lines = f.readAsStringSync().split('\n');
      for (var i = 0; i < lines.length; i++) {
        if (lines[i].trimLeft().startsWith('//')) continue;
        for (final m in literal.allMatches(lines[i])) {
          final text = m.group(2)!;
          if (text.startsWith('package:') || text.startsWith('assets/')) {
            continue;
          }
          if (turkish.hasMatch(text)) offenders.add('$rel:${i + 1}  $text');
        }
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}

/// The English keys, read from the table source so the test cannot drift from
/// it: the English block is the reference every other locale follows.
Set<String> _enKeys() {
  final src = File('lib/core/l10n/strings.dart').readAsStringSync();
  final start = src.indexOf("'en': {");
  final end = src.indexOf("'ar': {", start);
  final block = src.substring(start, end);
  return RegExp(
    r"^\s+'([^']+)':",
    multiLine: true,
  ).allMatches(block).map((m) => m.group(1)!).toSet();
}
