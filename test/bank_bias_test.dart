import 'dart:convert';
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
              as Map<String, dynamic>)['lessons'] as List<dynamic>;
  final rows = <Map<String, dynamic>>[
    for (final l in lessons)
      for (final q in ((l as Map<String, dynamic>)['quiz'] as List<dynamic>? ??
          const <dynamic>[]))
        q as Map<String, dynamic>,
  ];

  test('the bank has quiz rows to measure', () {
    expect(rows, isNotEmpty);
  });

  test('correct answer is the strictly longest choice in at most 45%', () {
    var longest = 0;
    for (final q in rows) {
      final lens = [for (final c in q['choices'] as List) (c as String).length];
      final max = lens.reduce((a, b) => a > b ? a : b);
      if (lens.where((l) => l == max).length != 1) continue;
      if (lens[q['ans'] as int] == max) longest++;
    }
    expect(longest / rows.length, lessThanOrEqualTo(0.45),
        reason: '$longest of ${rows.length} correct answers are the longest option');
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
      expect(c, greaterThanOrEqualTo(expected * 0.5),
          reason: 'slot $s is starved: $counts');
      expect(c, lessThanOrEqualTo(expected * 1.5),
          reason: 'slot $s is overloaded: $counts');
    }
  });
}
