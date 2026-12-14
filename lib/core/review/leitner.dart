import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Simple Leitner review of missed questions, on device only.
///
/// A missed question enters box 1 and is due the next day. Each correct
/// review moves it up one box and pushes the next review further out
/// (1, 2, 4, 8, 16 days). A miss sends it back to box 1. After a correct
/// answer in box 5 it leaves the schedule.
class Leitner {
  Leitner._();

  static const _key = 'leitner_v1';
  static const intervals = [1, 2, 4, 8, 16];

  /// questionId -> [box (1..5), due day number]
  static Map<String, List<int>> load(SharedPreferences p) {
    final raw = p.getString(_key);
    if (raw == null) return {};
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final e in j.entries)
          if (e.value is List && (e.value as List).length >= 2)
            e.key: [for (final v in (e.value as List)) (v as num).toInt()],
      };
    } catch (_) {
      return {};
    }
  }

  /// Whole days since 1970-01-01 in local time, so "tomorrow" is stable.
  static int dayNumber(DateTime d) =>
      DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;

  static Map<String, List<int>> apply(
    Map<String, List<int>> cur,
    String id,
    bool correct,
    int today,
  ) {
    final m = {for (final e in cur.entries) e.key: List<int>.of(e.value)};
    final entry = m[id];
    if (!correct) {
      m[id] = [1, today + intervals[0]];
    } else if (entry != null) {
      final box = entry[0] + 1;
      if (box > intervals.length) {
        m.remove(id);
      } else {
        m[id] = [box, today + intervals[box - 1]];
      }
    }
    return m;
  }

  static Future<void> record(
    SharedPreferences p,
    String id,
    bool correct, [
    DateTime? now,
  ]) async {
    final m = apply(load(p), id, correct, dayNumber(now ?? DateTime.now()));
    await p.setString(_key, jsonEncode(m));
  }

  /// Ids whose review is due today or earlier, oldest first.
  static List<String> dueIds(SharedPreferences p, [DateTime? now]) {
    final today = dayNumber(now ?? DateTime.now());
    final due = load(p).entries.where((e) => e.value[1] <= today).toList()
      ..sort((a, b) => a.value[1].compareTo(b.value[1]));
    return [for (final e in due) e.key];
  }

  static int scheduledCount(SharedPreferences p) => load(p).length;
}
