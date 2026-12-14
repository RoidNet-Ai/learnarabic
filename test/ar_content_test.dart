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
    final j = jsonDecode(
      File('assets/lessons/lessons.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    lessons = (j['lessons'] as List)
        .cast<Map<String, dynamic>>()
        .map(Lesson.fromJson)
        .toList();
  });

  test('every grammar note title is Arabic', () {
    expect(lessons.length, 60);
    var withAr = 0;
    for (final l in lessons) {
      expect(
        l.grammar.pointAr,
        isNotEmpty,
        reason: '${l.id} has no Arabic grammar note title',
      );
      expect(
        l.grammar.pointAr,
        isNot(l.grammar.point),
        reason: '${l.id} Arabic note title is still the English one',
      );
      expect(
        l.grammar.pointFor('ar'),
        l.grammar.pointAr,
        reason: '${l.id} does not select its Arabic note title',
      );
      withAr++;
    }
    // ignore: avoid_print
    print('grammar note titles: $withAr/${lessons.length}');
    expect(withAr, lessons.length);
  });

  test('every grammar note explanation is Arabic', () {
    var withAr = 0;
    for (final l in lessons) {
      expect(
        l.grammar.explainAr,
        isNotEmpty,
        reason: '${l.id} has no Arabic grammar note explanation',
      );
      expect(
        l.grammar.explainAr,
        isNot(l.grammar.explain),
        reason: '${l.id} Arabic explanation is still the English one',
      );
      expect(
        l.grammar.explainFor('ar'),
        l.grammar.explainAr,
        reason: '${l.id} does not select its Arabic explanation',
      );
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
        expect(
          p.glossAr,
          isNotEmpty,
          reason: '${l.id} phrase "${p.en}" has no Arabic gloss',
        );
        expect(
          p.glossAr,
          isNot(p.en),
          reason:
              '${l.id} phrase "${p.en}" Arabic gloss is still the English one',
        );
        expect(
          p.gloss('ar'),
          p.glossAr,
          reason: '${l.id} phrase "${p.en}" does not select its Arabic gloss',
        );
        withAr++;
      }
    }
    // ignore: avoid_print
    print('phrase glosses: $withAr/$total');
    expect(withAr, total);
  });
  test('every quiz option set that needs Arabic has it', () {
    // A choice written in Arabic script needs nothing: it reads the same in
    // every UI language. A choice written in Latin letters does, and the ar UI
    // otherwise shows English options under an Arabic prompt.
    //
    // One set cannot carry over, and it is listed rather than skipped quietly:
    // l15:0 asks how ash-shams is pronounced, and its three options differ only
    // in how the lam is said, which the Arabic script does not write. Rendering
    // them in Arabic would erase the distinction the question is about, so the
    // transliterations stay and the gap is named here.
    const pronunciationOnly = {'l15:0'};
    final latin = RegExp(r'[A-Za-z]');
    var needAr = 0;
    var withAr = 0;
    final missing = <String>[];
    for (final l in lessons) {
      for (var i = 0; i < l.quiz.length; i++) {
        final q = l.quiz[i];
        final key = '${l.id}:$i';
        final needs = q.choices.any(latin.hasMatch);
        if (!needs || pronunciationOnly.contains(key)) continue;
        needAr++;
        if (q.choicesAr.length == q.choices.length &&
            q.choicesAr.isNotEmpty &&
            q.choicesAr.every((c) => c.trim().isNotEmpty)) {
          expect(
            q.options('ar'),
            q.choicesAr,
            reason: '$key does not select its Arabic options',
          );
          withAr++;
        } else {
          missing.add(key);
        }
      }
    }
    // ignore: avoid_print
    print('option sets in Arabic: $withAr/$needAr');
    expect(
      missing,
      isEmpty,
      reason: 'no Arabic options: ${missing.join(", ")}',
    );
    expect(withAr, needAr);
  });
}
