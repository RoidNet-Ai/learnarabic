import '../../core/lesson_ad_unlock.dart';
import '../../core/ads/native_ad_card.dart';
import '../../core/tts/speak.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/billing/billing.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/lesson.dart';
import '../../core/review/review_store.dart';
import '../../core/state/app_state.dart';
import '../../core/ads/fullscreen_ads.dart';
import '../paywall/paywall_page.dart';
import 'practice.dart';

class LessonPage extends ConsumerStatefulWidget {
  const LessonPage({super.key, required this.lesson, this.seed});

  /// Fixes the choice order for a capture. Unset in the app, where the order is
  /// reseeded from the clock on every presentation so a learner never learns a
  /// position instead of the word.
  final int? seed;
  final Lesson lesson;

  @override
  ConsumerState<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends ConsumerState<LessonPage> {
  int _qi = -1; // -1 = lesson; 0..n-1 = quiz index; n = result
  bool _interShown = false;
  Set<String> _adUnlocked = {};

  /// Lessons one day may open by ad, and the last-lesson rule, both live in
  /// LessonAdUnlock so the home list and this screen cannot disagree.
  static const int _adUnlocksPerDay = LessonAdUnlock.perDay;

  @override
  void initState() {
    super.initState();
    FullScreenAds.preloadInterstitial();
    LessonAdUnlock.unlocked().then((ids) {
      if (!mounted) return;
      setState(() => _adUnlocked = ids);
    });
  }

  Future<void> _adUnlock() async {
    final all = ref.read(courseProvider).value?.lessons ?? const <Lesson>[];
    await LessonAdUnlock.grant(
      lessonId: lesson.id,
      index: lesson.index,
      total: all.length,
    );
  }

  Future<void> _watchAdToUnlock() async {
    // No ad is shown once the day's three lessons are used, and the last
    // lesson of the course is never opened by an ad.
    final all = ref.read(courseProvider).value?.lessons ?? const <Lesson>[];
    final refused = LessonAdUnlock.refuseReason(
      index: lesson.index,
      total: all.length,
      used: _adUnlocked.length,
    );
    if (refused != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr('adBonusUsed'))));
      return;
    }
    // Strictly opt-in: unlock only on the SDK reward callback.
    final shown = await FullScreenAds.showRewarded(onEarned: _adUnlock);
    if (!mounted) return;
    if (!shown) {
      context.push(
        '/paywall',
        extra: const PaywallArgs(source: PaywallSource.limit),
      );
      return;
    }
    final now = await LessonAdUnlock.unlocked();
    if (!mounted) return;
    setState(() => _adUnlocked = now);
  }

  int _correct = 0;
  int? _picked;
  late int _seed = widget.seed ?? DateTime.now().microsecondsSinceEpoch;
  bool _recorded = false;

  Lesson get lesson => widget.lesson;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(courseProvider).value?.lessons ?? const <Lesson>[];
    final free = lesson.free;
    final billing = ref.watch(billingProvider);
    final locked = billing.gating && !free && !_adUnlocked.contains(lesson.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.title(Localizations.localeOf(context).languageCode)),
      ),
      body: locked
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_outline, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      context.tr('lockedTitle'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.tr('lockedBody', {
                        'free': '${all.where((l) => l.free).length}',
                        'total': '${all.length}',
                      }),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.push(
                        '/paywall',
                        extra: const PaywallArgs(source: PaywallSource.limit),
                      ),
                      child: Text(context.tr('viewPro')),
                    ),
                    const SizedBox(height: 8),
                    // The last lesson of the course is never opened by an ad,
                    // so it gets no entry at all. Once the day's three are
                    // used, the entry becomes a plain line saying so.
                    if (lesson.index < all.length - 1)
                      if (_adUnlocked.length < _adUnlocksPerDay)
                        OutlinedButton(
                          onPressed: _watchAdToUnlock,
                          child: Text(context.tr('watchAdUnlock')),
                        )
                      else
                        Text(
                          context.tr('adBonusUsed'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                  ],
                ),
              ),
            )
          : _qi == -2
          ? PracticeView(
              lesson: lesson,
              seed: widget.seed,
              onDone: () => setState(() => _qi = -1),
            )
          : _qi == -1
          ? _lessonBody(context, all)
          : _quiz(context),
    );
  }

  Widget _lessonBody(BuildContext context, List<Lesson> all) {
    final progress = ref.watch(progressProvider);
    final theme = Theme.of(context);
    final code = Localizations.localeOf(context).languageCode;
    final done = progress.doneIds.contains(lesson.id);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(context.tr('phrasesTitle'), style: theme.textTheme.titleMedium),
        for (final p in lesson.phrases)
          Card(
            margin: const EdgeInsets.symmetric(vertical: 5),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          p.ar,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.8,
                          ),
                        ),
                      ),
                      SpeakPhraseButton(text: p.ar),
                    ],
                  ),
                  Text(
                    p.tr,
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.secondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    p.gloss(code),
                    // The gloss is Arabic whenever the UI is, and an Arabic
                    // sentence forced left to right puts its question mark and
                    // its commas at the wrong end. The gate in
                    // test/ar_content_test.dart keeps the Arabic value present,
                    // so the direction follows the UI language here.
                    textDirection: code == 'ar'
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        if (lesson.dialogue.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(context.tr('dialogueTitle'), style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final d in lesson.dialogue)
            Card(
              margin: const EdgeInsets.symmetric(vertical: 5),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 14,
                          child: Text(
                            d.speaker,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            d.ar,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            style: theme.textTheme.titleMedium?.copyWith(
                              height: 1.8,
                            ),
                          ),
                        ),
                        SpeakPhraseButton(text: d.ar),
                      ],
                    ),
                    Text(
                      d.tr,
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.secondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      d.gloss(code),
                      textDirection: code == 'ar'
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
        ],
        const SizedBox(height: 8),
        Card(
          color: theme.colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.tr('grammarTitle')}: ${lesson.grammar.pointFor(code)}',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  lesson.grammar.explainFor(code),
                  textDirection: code == 'ar'
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.fitness_center_outlined),
              label: Text(context.tr('practiceStart')),
              onPressed: () => setState(() => _qi = -2),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              icon: const Icon(Icons.quiz_outlined),
              label: Text(context.tr('quizStart')),
              onPressed: () => setState(() {
                _qi = 0;
                _correct = 0;
                _picked = null;
                _recorded = false;
              }),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: Icon(done ? Icons.check_circle : Icons.check),
              label: Text(context.tr(done ? 'lessonDone' : 'markDone')),
              onPressed: done
                  ? null
                  : () async {
                      await ref
                          .read(progressProvider.notifier)
                          .markDone(lesson.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(context.tr('lessonComplete'))),
                        );
                      }
                    },
            ),
          ],
        ),
        if (lesson.index + 1 < all.length) ...[
          const SizedBox(height: 8),
          TextButton(
            child: Text(context.tr('nextLesson')),
            onPressed: () => context.pushReplacement(
              '/lesson',
              extra: all[lesson.index + 1],
            ),
          ),
        ],
      ],
    );
  }

  Widget _quiz(BuildContext context) {
    final strings = Strings.of(context);
    if (_qi >= lesson.quiz.length) {
      if (!_interShown) {
        _interShown = true;
        // Natural break: the lesson quiz is finished, result is on screen.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          FullScreenAds.maybeShowInterstitial();
        });
      }
      final good = _correct == lesson.quiz.length;
      if (!_recorded) {
        _recorded = true;
        Future.microtask(() {
          final n = ref.read(progressProvider.notifier);
          n.recordQuiz(lesson.id, _correct);
          n.markDone(lesson.id);
        });
      }
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                good ? Icons.celebration : Icons.menu_book,
                size: 56,
                color: good
                    ? Colors.amber
                    : Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                strings.t('quizResult', {'n': '$_correct'}),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                strings.t(good ? 'quizGood' : 'quizTry'),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => setState(() {
                  _qi = 0;
                  _correct = 0;
                  _picked = null;
                  _recorded = false;
                  _seed++; // fresh choice order on retry
                }),
                child: Text(strings.t('quizRetry')),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => setState(() => _qi = -1),
                child: Text(strings.t('back')),
              ),
            ],
          ),
        ),
      );
    }

    final q = lesson.quiz[_qi];
    final answered = _picked != null;
    // Choices shuffled per presentation; i stays the original index, so
    // correctness (i == q.ans) is tracked wherever the answer lands.
    final order = q.shuffledOrder(stableHash([_seed, lesson.id, _qi]));
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          counterText(_qi + 1, lesson.quiz.length),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Text(
          q.prompt(strings.code),
          textDirection: strings.code == 'ar'
              ? TextDirection.rtl
              : TextDirection.ltr,
          textAlign: strings.code == 'ar' ? TextAlign.right : TextAlign.left,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 20),
        for (final i in order)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                side: answered
                    ? BorderSide(
                        width: 2,
                        color: i == q.ans
                            ? Colors.green
                            : (i == _picked ? Colors.red : Colors.grey),
                      )
                    : const BorderSide(color: Colors.grey),
              ),
              onPressed: answered
                  ? null
                  : () {
                      setState(() {
                        _picked = i;
                        if (i == q.ans) _correct++;
                      });
                      ReviewStore.record(
                        ref.read(prefsProvider),
                        lesson.id,
                        _qi,
                        i == q.ans,
                      );
                    },
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  q.options(strings.code)[i],
                  // Arabic choices lay out right to left, like the prompt above
                  // them; a forced ltr puts their punctuation at the wrong end.
                  textDirection: strings.code == 'ar'
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
          ),
        const NativeAdCard(),
        if (answered)
          FilledButton(
            onPressed: () => setState(() {
              _qi++;
              _picked = null;
            }),
            child: Text(strings.t('continue')),
          ),
      ],
    );
  }
}
