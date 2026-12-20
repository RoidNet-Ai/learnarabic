import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/billing/billing.dart';
import '../../core/l10n/strings.dart';
import '../../core/lesson_ad_unlock.dart';
import '../../core/models/lesson.dart';
import '../../core/review/leitner.dart';
import '../../core/review/review_store.dart';
import '../../core/state/app_state.dart';

/// Review of missed quiz questions: a list of what is scheduled, and a
/// session over the questions that are due today.
class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({super.key});

  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  List<String>? _session; // question ids in this session
  Set<String> _adUnlocked = {};

  @override
  void initState() {
    super.initState();
    LessonAdUnlock.unlocked().then((ids) {
      if (mounted) setState(() => _adUnlocked = ids);
    });
  }

  /// Paid lessons' questions stay out of review while gating applies, so
  /// review cannot leak content the lesson screen locks. When billing is
  /// not gating (Pro) all are open; a failed RevenueCat init still gates.
  bool _visible(Lesson lesson) =>
      !ref.read(billingProvider).gating ||
      lesson.free ||
      _adUnlocked.contains(lesson.id);
  int _i = 0;
  int? _picked;
  int _right = 0;
  final int _seed = DateTime.now().microsecondsSinceEpoch;

  (Lesson, int)? _find(List<Lesson> lessons, String id) {
    final k = id.lastIndexOf(':');
    if (k < 0) return null;
    final qi = int.tryParse(id.substring(k + 1));
    if (qi == null) return null;
    for (final l in lessons) {
      if (l.id == id.substring(0, k) && qi >= 0 && qi < l.quiz.length) {
        return (l, qi);
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final course = ref.watch(courseProvider);
    final prefs = ref.watch(prefsProvider);
    final lang = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('reviewTitle'))),
      body: course.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (c) {
          final s = _session;
          if (s != null) {
            return _sessionView(context, c.lessons, s, prefs, lang);
          }
          return _overview(context, c.lessons, prefs, lang);
        },
      ),
    );
  }

  Widget _overview(
    BuildContext context,
    List<Lesson> lessons,
    prefs,
    String lang,
  ) {
    final due = Leitner.dueIds(prefs).where((i) {
      final f = _find(lessons, i);
      return f != null && _visible(f.$1);
    }).toList();
    final all = Leitner.load(prefs).keys.where((i) {
      final f = _find(lessons, i);
      return f != null && _visible(f.$1);
    }).toList();
    final total = ReviewStore.total(prefs);
    final right = ReviewStore.correct(prefs);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          total == 0
              ? context.tr('answersNone')
              : context.tr('answersTally', {'c': '$right', 't': '$total'}),
          key: const Key('answers_tally'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const Key('review_start'),
          icon: const Icon(Icons.replay),
          label: Text(context.tr('reviewStart', {'n': '${due.length}'})),
          onPressed: due.isEmpty
              ? null
              : () => setState(() {
                  _session = due;
                  _i = 0;
                  _picked = null;
                  _right = 0;
                }),
        ),
        const SizedBox(height: 8),
        Text(
          context.tr('reviewNote'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        Text(
          context.tr('missedList', {'n': '${all.length}'}),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (all.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(context.tr('missedEmpty')),
          ),
        for (final id in all)
          if (_find(lessons, id) case (final l, final qi))
            Card(
              child: ListTile(
                title: Text(l.quiz[qi].prompt(lang)),
                subtitle: Text(
                  '${l.title(lang)}\n${l.quiz[qi].options(lang)[l.quiz[qi].ans]}',
                  textDirection: lang == 'ar'
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                ),
                isThreeLine: true,
              ),
            ),
      ],
    );
  }

  Widget _sessionView(
    BuildContext context,
    List<Lesson> lessons,
    List<String> s,
    prefs,
    String lang,
  ) {
    if (_i >= s.length) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.tr('reviewDone', {'c': '$_right', 't': '${s.length}'}),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => setState(() => _session = null),
                child: Text(context.tr('back')),
              ),
            ],
          ),
        ),
      );
    }
    final f = _find(lessons, s[_i]);
    if (f == null) {
      return Center(
        child: FilledButton(
          onPressed: () => setState(() {
            _i++;
            _picked = null;
          }),
          child: Text(context.tr('continue')),
        ),
      );
    }
    final (l, qi) = f;
    final q = l.quiz[qi];
    final answered = _picked != null;
    final order = q.shuffledOrder(stableHash([_seed, l.id, qi]));
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          counterText(_i + 1, s.length),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Text(q.prompt(lang), style: Theme.of(context).textTheme.titleLarge),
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
                  : () async {
                      final ok = i == q.ans;
                      setState(() {
                        _picked = i;
                        if (ok) _right++;
                      });
                      await ReviewStore.record(prefs, l.id, qi, ok);
                    },
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  q.options(lang)[i],
                  textDirection: lang == 'ar'
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
          ),
        if (answered)
          FilledButton(
            onPressed: () => setState(() {
              _i++;
              _picked = null;
            }),
            child: Text(context.tr('continue')),
          ),
      ],
    );
  }
}
