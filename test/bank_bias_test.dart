import 'dart:convert';
import 'dart:math' as math;
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the shape of the quiz bank, not the lesson prose.
///
/// Two things a learner can exploit without knowing any Arabic: pick the
/// longest option, or notice that the answer always sits in the same slot.
/// Both are properties of the whole bank, so they are asserted here once
/// rather than lesson by lesson.
void main() {
  final lessons =
      (jsonDecode(File('assets/lessons/lessons.json').readAsStringSync())
              as Map<String, dynamic>)['lessons']
          as List<dynamic>;
  final rows = <Map<String, dynamic>>[
    for (final l in lessons)
      for (final q
          in ((l as Map<String, dynamic>)['quiz'] as List<dynamic>? ??
              const <dynamic>[]))
        q as Map<String, dynamic>,
  ];

  test('the bank has quiz rows to measure', () {
    expect(rows, isNotEmpty);
  });

  // Every option list the bank carries is its own bank: this app ships the same
  // quiz in choices, choices_tr and choices_ar, and a cue can appear in one
  // while the others are clean. Each list is judged against its own chance,
  // which is (rows with a unique longest option / rows) / options, not a fixed
  // share, and against max(1.5 x chance, chance + 3 standard errors).
  const optionKeys = ['choices', 'choices_tr', 'choices_ar'];

  test('no option list carries a length cue', () {
    final reds = <String>[];
    for (final key in optionKeys) {
      final sub = [
        for (final q in rows)
          if (q[key] is List) q,
      ];
      if (sub.isEmpty) continue;
      final n = sub.length;
      final slots = (sub.first[key] as List).length;
      var uniq = 0, longest = 0;
      for (final q in sub) {
        final lens = [for (final c in q[key] as List) (c as String).length];
        final mx = lens.reduce((a, b) => a > b ? a : b);
        if (lens.where((l) => l == mx).length != 1) continue;
        uniq++;
        if (lens[q['ans'] as int] == mx) longest++;
      }
      if (uniq == 0) continue;
      final chance = (uniq / n) / slots;
      final sd = math.sqrt(chance * (1 - chance) / n);
      final ceiling = math.max(1.5 * chance, chance + 3 * sd);
      final obs = longest / n;
      final line =
          '$key n=$n chance=${(chance * 100).toStringAsFixed(1)}% '
          'ceiling=${(ceiling * 100).toStringAsFixed(1)}% '
          'observed=${(obs * 100).toStringAsFixed(1)}% = '
          '${(obs / chance).toStringAsFixed(2)}x chance';
      // ignore: avoid_print
      print((uniq < 30 ? 'SMALL ' : '') + line);
      if (uniq >= 30 && obs > ceiling) reds.add(line);
    }
    expect(reds, isEmpty, reason: reds.join('\n'));
  });

  test('correct answers are spread across every slot', () {
    final counts = <int, int>{};
    for (final q in rows) {
      final i = q['ans'] as int;
      counts[i] = (counts[i] ?? 0) + 1;
    }
    final slots = (rows.first['choices'] as List).length;
    final expected = rows.length / slots;
    for (var s = 0; s < slots; s++) {
      final c = counts[s] ?? 0;
      expect(
        c,
        greaterThanOrEqualTo(expected * 0.5),
        reason: 'slot $s is starved: $counts',
      );
      expect(
        c,
        lessThanOrEqualTo(expected * 1.5),
        reason: 'slot $s is overloaded: $counts',
      );
    }
  });
}
