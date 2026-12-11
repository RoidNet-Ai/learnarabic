// Guards the Arabic content set, surface by surface.
//
// The Arabic listing art is only as good as this corpus: a lesson that falls
// back to English shows an English screen inside an Arabic listing. Each
// surface is added here as its content lands, so a red gate always names a
// real gap and never a surface that has not been written yet.
//
// The Arabic is a rendering of the English that already ships. Where the
// English could not be carried cleanly the English is left in place and the
// surface is listed as a known gap rather than invented.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:learnarabic/core/models/lesson.dart';

void main() {
  late List<Lesson> lessons;
  setUpAll(() {
    final j = jsonDecode(File('assets/lessons/lessons.json').readAsStringSync())
        as Map<String, dynamic>;
    lessons = (j['lessons'] as List)
        .cast<Map<String, dynamic>>()
        .map(Lesson.fromJson)
        .toList();
  });

  test('every grammar note title is Arabic', () {
    expect(lessons.length, 31);
    var withAr = 0;
    for (final l in lessons) {
      expect(l.grammar.pointAr, isNotEmpty,
          reason: '${l.id} has no Arabic grammar note title');
      expect(l.grammar.pointAr, isNot(l.grammar.point),
          reason: '${l.id} Arabic note title is still the English one');
      expect(l.grammar.pointFor('ar'), l.grammar.pointAr,
          reason: '${l.id} does not select its Arabic note title');
      withAr++;
    }
    // ignore: avoid_print
    print('grammar note titles: $withAr/${lessons.length}');
    expect(withAr, lessons.length);
  });

  test('every grammar note explanation is Arabic', () {
    var withAr = 0;
    for (final l in lessons) {
      expect(l.grammar.explainAr, isNotEmpty,
          reason: '${l.id} has no Arabic grammar note explanation');
      expect(l.grammar.explainAr, isNot(l.grammar.explain),
          reason: '${l.id} Arabic explanation is still the English one');
      expect(l.grammar.explainFor('ar'), l.grammar.explainAr,
          reason: '${l.id} does not select its Arabic explanation');
      withAr++;
    }
    // ignore: avoid_print
    print('grammar note explanations: $withAr/${lessons.length}');
    expect(withAr, lessons.length);
  });
  test('every phrase gloss is Arabic', () {
    var total = 0;
    var withAr = 0;
    for (final l in lessons) {
      for (final p in l.phrases) {
        total++;
        expect(p.glossAr, isNotEmpty,
            reason: '${l.id} phrase "${p.en}" has no Arabic gloss');
        expect(p.glossAr, isNot(p.en),
            reason: '${l.id} phrase "${p.en}" Arabic gloss is still the English one');
        expect(p.gloss('ar'), p.glossAr,
            reason: '${l.id} phrase "${p.en}" does not select its Arabic gloss');
        withAr++;
      }
    }
    // ignore: avoid_print
    print('phrase glosses: $withAr/$total');
    expect(withAr, total);
  });
}
