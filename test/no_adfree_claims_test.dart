import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

// The app shows ads in the free tier. Never claim Pro removes, hides or
// blocks ads; describe Pro as supporting development / Pro features.
void main() {
  final claim = RegExp(
    r'remove[sd]? ads|removes? the ads|ad[- ]free|without ads|no ads|hide (the )?(banner|ads)|block ads|'
    r'zero ads|ads[- ]removal|إزالة الإعلانات|يزيل الإعلانات|بدون إعلانات|بلا إعلانات|إخفاء الإعلانات|'
    r'sin anuncios|quita(r)? (los )?anuncios|elimina(r)? (los )?anuncios|libre de anuncios|'
    r'reklams[ıi]z|reklamlar[ıi] (kald|gizle)|विज्ञापन[- ]?(मुक्त|हटा)|बिना विज्ञापन',
    caseSensitive: false);

  test('no ad-free claims in code, store text or docs', () {
    final hits = <String>[];
    for (final dir in ['lib', 'fastlane', 'assets']) {
      final d = Directory(dir);
      if (!d.existsSync()) continue;
      for (final f in d.listSync(recursive: true).whereType<File>()) {
        if (!RegExp(r'\.(dart|txt|md|json|yaml)$').hasMatch(f.path)) continue;
        if (f.path.contains('questions/')) continue;
        final text = f.readAsStringSync();
        for (final m in claim.allMatches(text)) {
          hits.add('${f.path}: ${m.group(0)}');
        }
      }
    }
    for (final name in ['README.md']) {
      final f = File(name);
      if (f.existsSync()) {
        for (final m in claim.allMatches(f.readAsStringSync())) {
          hits.add('$name: ${m.group(0)}');
        }
      }
    }
    expect(hits, isEmpty);
  });
}
