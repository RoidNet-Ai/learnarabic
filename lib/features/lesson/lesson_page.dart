import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/billing/billing.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/lesson.dart';
import '../../core/review/review_store.dart';
import '../../core/state/app_state.dart';
import '../paywall/paywall_page.dart';

class LessonPage extends ConsumerStatefulWidget {
  const LessonPage({super.key, required this.lesson});
  final Lesson lesson;

  @override
  ConsumerState<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends ConsumerState<LessonPage> {
  int _qi = -1; // -1 = lesson; 0..n-1 = quiz index; n = result
  int _correct = 0;
  int? _picked;
  bool _recorded = false;

  Lesson get lesson => widget.lesson;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(courseProvider).value?.lessons ?? const <Lesson>[];
    final free = lesson.index < AppConfig.freeLessons;
    final billing = ref.watch(billingProvider);
    final locked = billing.gating && !free;

    return Scaffold(
      appBar: AppBar(title: Text(lesson.title(Localizations.localeOf(context).languageCode))),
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
                    Text(context.tr('lockedBody'), textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.push(
                        '/paywall',
                        extra: const PaywallArgs(source: PaywallSource.limit),
                      ),
                      child: Text(context.tr('viewPro')),
                    ),
                  ],
                ),
              ),
            )
          : _qi == -1
          ? _lessonBody(context, all)
          : _quiz(context),
    );
  }

  Widget _lessonBody(BuildContext context, List<Lesson> all) {
    final progress = ref.watch(progressProvider);
    final theme = Theme.of(context);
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
                  SizedBox(
                    width: double.infinity,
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
                  Text(
                    p.tr,
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.secondary,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(p.en, textDirection: TextDirection.ltr, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
        Card(
          color: theme.colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.tr('grammarTitle')}: ${lesson.grammar.point}',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  lesson.grammar.explain,
                  textDirection: TextDirection.ltr,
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
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          '${_qi + 1} / ${lesson.quiz.length}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Text(q.q, textDirection: TextDirection.ltr, textAlign: TextAlign.left, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 20),
        for (int i = 0; i < q.choices.length; i++)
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
                      ReviewStore.record(ref.read(prefsProvider), lesson.id,
                          _qi, i == q.ans);
                    },
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  q.choices[i],
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
          ),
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
