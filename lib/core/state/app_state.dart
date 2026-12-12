import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final prefsProvider = Provider<SharedPreferences>(
    (_) => throw UnimplementedError('override in main()'));

/// Values the settings controls can show. A stored value outside these lists
/// would leave the language dropdown with no selected label.
const Set<String> kThemeCodes = {'system', 'light', 'dark'};
const Set<String> kLocaleCodes = {'system', 'en', 'ar', 'tr'};

class ProgressData {
  const ProgressData({
    this.themeCode = 'system',
    this.localeCode = 'system',
    this.onboarded = false,
    this.disclaimerAccepted = false,
    this.firstPaywallShown = false,
    this.resultPaywallShown = false,
    this.welcomeShown = false,
    this.testWindow = '',
    this.showPron = true,
    this.streakDays = 0,
    this.lastActiveDay = '',
    this.doneIds = const <String>[],
    this.quizBest = const <String, int>{},
    this.savedIds = const <String>[],
  });

  final String themeCode; // system | light | dark
  final String localeCode; // system | en | ar
  final bool onboarded;
  final bool disclaimerAccepted;
  final bool firstPaywallShown;
  final bool resultPaywallShown;
  final bool welcomeShown;
  final String testWindow;
  final bool showPron;
  final int streakDays;
  final String lastActiveDay; // yyyy-mm-dd local
  final List<String> doneIds;
  final Map<String, int> quizBest;
  final List<String> savedIds;

  ProgressData copyWith({
    String? themeCode,
    String? localeCode,
    bool? onboarded,
    bool? disclaimerAccepted,
    bool? firstPaywallShown,
    bool? resultPaywallShown,
    bool? welcomeShown,
    String? testWindow,
    bool? showPron,
    int? streakDays,
    String? lastActiveDay,
    List<String>? doneIds,
    Map<String, int>? quizBest,
    List<String>? savedIds,
  }) =>
      ProgressData(
        themeCode: themeCode ?? this.themeCode,
        localeCode: localeCode ?? this.localeCode,
        onboarded: onboarded ?? this.onboarded,
        disclaimerAccepted: disclaimerAccepted ?? this.disclaimerAccepted,
        firstPaywallShown: firstPaywallShown ?? this.firstPaywallShown,
        resultPaywallShown: resultPaywallShown ?? this.resultPaywallShown,
        welcomeShown: welcomeShown ?? this.welcomeShown,
        testWindow: testWindow ?? this.testWindow,
        showPron: showPron ?? this.showPron,
        streakDays: streakDays ?? this.streakDays,
        lastActiveDay: lastActiveDay ?? this.lastActiveDay,
        doneIds: doneIds ?? this.doneIds,
        quizBest: quizBest ?? this.quizBest,
        savedIds: savedIds ?? this.savedIds,
      );

  Map<String, dynamic> toJson() => {
        'themeCode': themeCode,
        'localeCode': localeCode,
        'onboarded': onboarded,
        'disclaimerAccepted': disclaimerAccepted,
        'firstPaywallShown': firstPaywallShown,
        'resultPaywallShown': resultPaywallShown,
        'welcomeShown': welcomeShown,
        'testWindow': testWindow,
        'showPron': showPron,
        'streakDays': streakDays,
        'lastActiveDay': lastActiveDay,
        'doneIds': doneIds,
        'quizBest': quizBest,
        'savedIds': savedIds,
      };

  static ProgressData fromJson(Map<String, dynamic> j) => ProgressData(
        themeCode: j['themeCode'] as String? ?? 'system',
        localeCode: j['localeCode'] as String? ?? 'system',
        onboarded: j['onboarded'] as bool? ?? false,
        disclaimerAccepted: j['disclaimerAccepted'] as bool? ?? false,
        firstPaywallShown: j['firstPaywallShown'] as bool? ?? false,
        resultPaywallShown: j['resultPaywallShown'] as bool? ?? false,
        welcomeShown: j['welcomeShown'] as bool? ?? false,
        testWindow: j['testWindow'] as String? ?? '',
        showPron: j['showPron'] as bool? ?? true,
        streakDays: j['streakDays'] as int? ?? 0,
        lastActiveDay: j['lastActiveDay'] as String? ?? '',
        doneIds: (j['doneIds'] as List? ?? const []).cast<String>(),
        quizBest: (j['quizBest'] as Map? ?? const {}).map((k, v) => MapEntry('$k', v as int)),
        savedIds: (j['savedIds'] as List? ?? const []).cast<String>(),
      );
  /// Replaces any stored value the controls cannot show with the default.
  ProgressData sanitized() => copyWith(
        themeCode: kThemeCodes.contains(themeCode) ? themeCode : 'system',
        localeCode: kLocaleCodes.contains(localeCode) ? localeCode : 'system',
      );
}

class ProgressNotifier extends Notifier<ProgressData> {
  static const _key = 'learnarabic_progress_v1';

  @override
  ProgressData build() {
    final prefs = ref.watch(prefsProvider);
    final raw = prefs.getString(_key);
    if (raw == null) return const ProgressData();
    try {
      final data =
          ProgressData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      final clean = data.sanitized();
      if (clean.themeCode != data.themeCode ||
          clean.localeCode != data.localeCode) {
        Future.microtask(_save);
      }
      return clean;
    } catch (_) {
      return const ProgressData();
    }
  }

  Future<void> _save() async {
    await ref.read(prefsProvider).setString(_key, jsonEncode(state.toJson()));
  }

  Future<void> setTheme(String code) async {
    state = state.copyWith(themeCode: code);
    await _save();
  }

  Future<void> setLocale(String code) async {
    state = state.copyWith(localeCode: code);
    await _save();
  }

  Future<void> setOnboarded() async {
    state = state.copyWith(onboarded: true);
    await _save();
  }

  Future<void> acceptDisclaimer() async {
    state = state.copyWith(disclaimerAccepted: true);
    await _save();
  }

  Future<void> markPaywall(
      {bool first = false, bool result = false, bool welcome = false}) async {
    if (first) state = state.copyWith(firstPaywallShown: true);
    if (result) state = state.copyWith(resultPaywallShown: true);
    if (welcome) state = state.copyWith(welcomeShown: true);
    await _save();
  }

  Future<void> setShowPron(bool v) async {
    state = state.copyWith(showPron: v);
    await _save();
  }

  Future<void> markDone(String id) async {
    if (state.doneIds.contains(id)) return;
    state = state.copyWith(doneIds: [...state.doneIds, id]);
    _touchStreak();
    await _save();
  }

  void _touchStreak() {
    final now = DateTime.now();
    final today =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    if (state.lastActiveDay == today) return;
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final y =
        '${yesterday.year.toString().padLeft(4, '0')}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
    final streak = state.lastActiveDay == y ? state.streakDays + 1 : 1;
    state = state.copyWith(streakDays: streak, lastActiveDay: today);
  }

  Future<void> recordQuiz(String id, int correct) async {
    final m = Map<String, int>.from(state.quizBest);
    if ((m[id] ?? -1) < correct) m[id] = correct;
    state = state.copyWith(quizBest: m);
    await _save();
  }

  Future<void> toggleSaved(String id) async {
    final s = List<String>.from(state.savedIds);
    s.contains(id) ? s.remove(id) : s.add(id);
    state = state.copyWith(savedIds: s);
    await _save();
  }

  Future<void> resetAll() async {
    state = const ProgressData();
    await _save();
  }
}

final progressProvider =
    NotifierProvider<ProgressNotifier, ProgressData>(ProgressNotifier.new);
