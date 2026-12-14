// Guards the Turkish content set. The Turkish listing art is only as good as
// this corpus: a lesson that falls back to English would show an English
// screen inside a Turkish listing.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:learnarabic/core/models/lesson.dart';

void main() {
  test('every unit and lesson carries Turkish content', () {
    final j = jsonDecode(
      File('assets/lessons/lessons.json').readAsStringSync(),
    ) as Map<String, dynamic>;

    final units = (j['units'] as List)
        .cast<Map<String, dynamic>>()
        .map(CourseUnit.fromJson)
        .toList();
    for (final u in units) {
      expect(
        u.title('tr'),
        isNotEmpty,
        reason: 'unit ${u.id} has no Turkish title',
      );
      expect(
        u.title('tr'),
        isNot(u.titleEn),
        reason: 'unit ${u.id} Turkish title is the English one',
      );
    }

    final lessons = (j['lessons'] as List)
        .cast<Map<String, dynamic>>()
        .map(Lesson.fromJson)
        .toList();
    expect(lessons.length, 60);

    var withTr = 0;
    for (final l in lessons) {
      expect(l.title('tr'), isNotEmpty, reason: '${l.id} has no Turkish title');
      expect(
        l.title('tr'),
        isNot(l.titleEn),
        reason: '${l.id} Turkish title is the English one',
      );
      expect(
        l.grammar.pointFor('tr'),
        isNot(l.grammar.point),
        reason: '${l.id} grammar point is still English',
      );
      expect(
        l.grammar.explainFor('tr'),
        isNot(l.grammar.explain),
        reason: '${l.id} grammar note is still English',
      );
      for (final p in l.phrases) {
        expect(
          p.gloss('tr'),
          isNotEmpty,
          reason: '${l.id} phrase has no Turkish gloss',
        );
        expect(
          p.gloss('tr'),
          isNot(p.en),
          reason: '${l.id} phrase gloss ${p.en} is still English',
        );
      }
      for (final q in l.quiz) {
        expect(
          q.prompt('tr'),
          isNotEmpty,
          reason: '${l.id} question has no Turkish text',
        );
        expect(
          q.prompt('tr'),
          isNot(q.q),
          reason: '${l.id} question is still English',
        );
        if (q.choicesTr.isNotEmpty) {
          withTr++;
          expect(q.choicesTr.length, q.choices.length, reason: l.id);
          for (final c in q.choicesTr) {
            expect(
              c,
              isNotEmpty,
              reason: '${l.id} has an empty Turkish option',
            );
          }
        }
      }
    }
    // Most option lists are English words and need a Turkish list; a few are
    // Arabic script or Latin transliteration that read the same in Turkish.
    expect(withTr, greaterThanOrEqualTo(400));

    // Arabic and English keep exactly the behaviour they had before the
    // Turkish fields existed: Arabic title and prompt, English gloss.
    final l09 = lessons.firstWhere((l) => l.id == 'l09');
    expect(l09.title('ar'), l09.titleAr);
    expect(l09.title('en'), l09.titleEn);
    expect(l09.title('tr'), l09.titleTr);
    // The Arabic phrase gloss now exists too, so the Arabic UI reads it
    // instead of the English gloss. Before the Arabic corpus landed this
    // was l09.phrases.first.en; the assertion moved with the content, it was
    // not loosened.
    expect(l09.phrases.first.gloss('ar'), l09.phrases.first.glossAr);
    expect(l09.phrases.first.gloss('en'), l09.phrases.first.en);
    expect(l09.phrases.first.gloss('tr'), l09.phrases.first.glossTr);
    // The Arabic grammar note title now exists, so the Arabic UI reads it
    // instead of the English one. Before the Arabic corpus landed this was
    // l09.grammar.point; the assertion moved with the content, it was not
    // loosened.
    expect(l09.grammar.pointFor('ar'), l09.grammar.pointAr);
    expect(l09.grammar.explainFor('en'), l09.grammar.explain);
    for (final q in l09.quiz) {
      expect(q.prompt('ar'), q.qAr);
      expect(q.prompt('en'), q.q);
      // The Arabic option list exists now, so the Arabic UI reads it instead
      // of the English choices. Before the Arabic corpus landed this was
      // q.choices; the assertion moved with the content, it was not loosened.
      expect(q.options('ar'), q.choicesAr);
      expect(q.options('en'), q.choices);
    }
    final script = units.firstWhere((u) => u.id == 'script');
    expect(script.title('ar'), script.titleAr);
    expect(script.title('en'), script.titleEn);
    expect(script.title('tr'), script.titleTr);
  });
}
