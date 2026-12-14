import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:learnarabic/core/models/lesson.dart';

void main() {
  test('course is well formed', () {
    final j = jsonDecode(
      File('assets/lessons/lessons.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final unitIds = (j['units'] as List)
        .cast<Map<String, dynamic>>()
        .map(CourseUnit.fromJson)
        .map((u) => u.id)
        .toSet();
    final items = (j['lessons'] as List).cast<Map<String, dynamic>>();
    expect(items.length, 60);
    final ids = <String>{};
    final titles = <String>{};
    for (final m in items) {
      final l = Lesson.fromJson(m);
      expect(ids.add(l.id), isTrue, reason: 'duplicate id ${l.id}');
      expect(titles.add(l.titleEn), isTrue, reason: 'duplicate title ${l.id}');
      expect(unitIds.contains(l.unit), isTrue, reason: l.id);
      expect(l.phrases.length, 12, reason: l.id);
      for (final p in l.phrases) {
        expect(p.tr, isNotEmpty);
        expect(p.en, isNotEmpty);
        expect(p.ar, isNotEmpty);
      }
      expect(l.grammar.explain.length, greaterThan(30), reason: l.id);
      expect(l.quiz.length, 8, reason: l.id);
      expect(l.dialogue.length, 4, reason: l.id);
      for (final q in l.quiz) {
        expect(q.choices.length, 3, reason: '${l.id}/${q.q}');
        expect(q.choices.toSet().length, 3, reason: '${l.id}/${q.q}');
        expect(q.ans, inInclusiveRange(0, 2));
        // Every prompt has an Arabic version, and the locale picks it.
        expect(q.qAr.trim(), isNotEmpty, reason: '${l.id}/${q.q}');
        expect(
          RegExp(r'[\u0600-\u06FF]').hasMatch(q.qAr),
          isTrue,
          reason: 'no Arabic script in ${l.id}/${q.q}',
        );
        expect(q.qAr, isNot(q.q), reason: '${l.id}/${q.q}');
        expect(q.prompt('ar'), q.qAr, reason: '${l.id}/${q.q}');
        expect(q.prompt('en'), q.q, reason: '${l.id}/${q.q}');
      }
    }
  });

  test('ar strings cover every en key', () {
    final src = File('lib/core/l10n/strings.dart').readAsStringSync();
    final key = RegExp(r"^      '([^']+)':", multiLine: true);
    Set<String?> keysOf(String loc) {
      final start = src.indexOf("'$loc': {");
      final end = src.indexOf('\n    },', start);
      final block = src.substring(start, end > 0 ? end : src.length);
      return key.allMatches(block).map((m) => m.group(1)).toSet();
    }

    expect(keysOf('en').difference(keysOf('ar')), isEmpty);
    expect(keysOf('ar').difference(keysOf('en')), isEmpty);
  });
}
