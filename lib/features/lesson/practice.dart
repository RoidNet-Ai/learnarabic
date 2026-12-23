import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/lesson.dart';
import '../../core/tts/speak.dart';

/// Varied practice for one lesson, generated from its own phrases and
/// dialogue so every lesson carries the same five exercise types:
/// matching, fill-in-the-blank, word order, listening and writing.
/// The multiple-choice quiz stays separate (lesson_page) and Leitner
/// review keeps covering missed quiz questions.
class PracticeView extends StatefulWidget {
  const PracticeView({
    super.key,
    required this.lesson,
    required this.onDone,
    this.seed,
  });

  final Lesson lesson;
  final VoidCallback onDone;

  /// Fixes the tile order for a capture; unset in the app, where the order
  /// comes from a per-process hash so it is not the same every launch.
  final int? seed;

  @override
  State<PracticeView> createState() => _PracticeViewState();
}

String _normalize(String s) {
  var out = s.replaceAll(RegExp(r'[\u064B-\u0653\u0670\u0640]'), '');
  out = out
      .replaceAll(RegExp(r'[\u0625\u0623\u0622]'), '\u0627')
      .replaceAll('\u0649', '\u064A')
      .replaceAll('\u0629', '\u0647')
      .replaceAll(RegExp(r'[\u061F?\u060C,.!\u061B:\u00AB\u00BB"()]'), '')
      .trim();
  return out.replaceAll(RegExp(r'\s+'), ' ');
}

class _PracticeViewState extends State<PracticeView> {
  /// The capture passes a fixed seed; the app leaves it unset, so the salt is
  /// taken from the clock once per presentation and the order still changes
  /// between launches.
  late final int _salt = widget.seed ?? DateTime.now().microsecondsSinceEpoch;

  int _ex = 0; // 0 match, 1 fill, 2 order, 3 listen, 4 write, 5 done
  int _correct = 0;
  bool _answered = false;
  bool _lastOk = false;
  String _answerText = '';

  // Matching state.
  int? _selWord;
  final Set<int> _matched = {};
  int _matchMistakes = 0;

  // Order state: indices into the shuffled tiles.
  final List<int> _orderPicked = [];

  // Write state.
  final TextEditingController _write = TextEditingController();

  // Listening fallback when the device has no Arabic voice.
  bool _listenFallback = false;

  Lesson get lesson => widget.lesson;

  @override
  void dispose() {
    _write.dispose();
    super.dispose();
  }

  List<Phrase> _matchPhrases(String code) {
    final seen = <String>{};
    final out = <Phrase>[];
    for (final p in lesson.phrases) {
      if (seen.add(p.gloss(code))) out.add(p);
      if (out.length == 4) break;
    }
    return out;
  }

  (String, String, List<String>) _fillData() {
    // Longest dialogue line with at least four words; blank its longest word.
    var line = lesson.dialogue.isNotEmpty
        ? lesson.dialogue.first.ar
        : lesson.phrases.first.ar;
    for (final d in lesson.dialogue) {
      if (d.ar.split(' ').length > line.split(' ').length) line = d.ar;
    }
    final words = line.split(' ');
    var blank = 0;
    for (var i = 1; i < words.length; i++) {
      if (_normalize(words[i]).length > _normalize(words[blank]).length) {
        blank = i;
      }
    }
    final answer = words[blank];
    final shown = [...words]..[blank] = '___';
    final pool = <String>{
      for (final p in lesson.phrases) p.ar.split(' ').first,
      for (final d in lesson.dialogue) ...d.ar.split(' '),
    }..removeWhere((w) => _normalize(w) == _normalize(answer));
    final distractors = pool.take(2).toList();
    final choices = [answer, ...distractors]
      ..shuffle(Random(stableHash([_salt, lesson.id, 'fill'])));
    return (shown.join(' '), answer, choices);
  }

  List<String> _orderWords() {
    for (final d in lesson.dialogue) {
      final w = d.ar.split(' ');
      if (w.length >= 3 && w.length <= 7) return w;
    }
    return lesson.phrases.first.ar.split(' ');
  }

  void _finish(bool ok, String answerText) {
    setState(() {
      _answered = true;
      _lastOk = ok;
      _answerText = answerText;
      if (ok) _correct++;
    });
  }

  void _next() {
    setState(() {
      _ex++;
      _answered = false;
      _selWord = null;
      _orderPicked.clear();
      _listenFallback = false;
      _write.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    if (_ex >= 5) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.celebration, size: 56, color: Colors.amber),
              const SizedBox(height: 12),
              Text(
                context.tr('exDone', {'c': '$_correct', 't': '5'}),
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: widget.onDone,
                child: Text(context.tr('back')),
              ),
            ],
          ),
        ),
      );
    }
    final titles = ['exMatch', 'exFill', 'exOrder', 'exListen', 'exWrite'];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          counterText(_ex + 1, 5),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Text(
          context.tr(titles[_ex]),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 20),
        switch (_ex) {
          0 => _match(context, code),
          1 => _fill(context),
          2 => _order(context),
          3 => _listen(context, code),
          _ => _writeEx(context, code),
        },
        if (_answered) ...[
          const SizedBox(height: 16),
          Text(
            _lastOk
                ? context.tr('exCorrect')
                : context.tr('exWrong', {'n': _answerText}),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: _lastOk ? Colors.green : Colors.red,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: _next, child: Text(context.tr('continue'))),
        ],
      ],
    );
  }

  Widget _match(BuildContext context, String code) {
    final phrases = _matchPhrases(code);
    final glossOrder = [for (var i = 0; i < phrases.length; i++) i]
      ..shuffle(Random(stableHash([_salt, lesson.id, 'match'])));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.tr('exTapWord')),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < phrases.length; i++)
              ChoiceChip(
                label: Text(phrases[i].ar, textDirection: TextDirection.rtl),
                selected: _selWord == i,
                onSelected: _matched.contains(i) || _answered
                    ? null
                    : (_) => setState(() => _selWord = i),
              ),
          ],
        ),
        const SizedBox(height: 16),
        for (final gi in glossOrder)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton(
              onPressed: _matched.contains(gi) || _answered || _selWord == null
                  ? null
                  : () {
                      if (_selWord == gi) {
                        setState(() {
                          _matched.add(gi);
                          _selWord = null;
                        });
                        if (_matched.length == phrases.length) {
                          _finish(
                            _matchMistakes == 0,
                            phrases.map((p) => p.ar).join('\u060C '),
                          );
                        }
                      } else {
                        setState(() => _matchMistakes++);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(context.tr('quizTry'))),
                        );
                      }
                    },
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(phrases[gi].gloss(code)),
              ),
            ),
          ),
      ],
    );
  }

  Widget _fill(BuildContext context) {
    final (shown, answer, choices) = _fillData();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          shown,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(height: 1.8),
        ),
        const SizedBox(height: 20),
        for (final c in choices)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton(
              onPressed: _answered
                  ? null
                  : () => _finish(_normalize(c) == _normalize(answer), answer),
              child: Text(c, textDirection: TextDirection.rtl),
            ),
          ),
      ],
    );
  }

  Widget _order(BuildContext context) {
    final words = _orderWords();
    final tiles = [for (var i = 0; i < words.length; i++) i]
      ..shuffle(Random(stableHash([_salt, lesson.id, 'order'])));
    final pickedWords = [for (final i in _orderPicked) words[i]];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Theme.of(context).colorScheme.outline),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            pickedWords.isEmpty ? '…' : pickedWords.join(' '),
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(height: 1.8),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          textDirection: TextDirection.rtl,
          children: [
            for (final i in tiles)
              ChoiceChip(
                label: Text(words[i], textDirection: TextDirection.rtl),
                selected: _orderPicked.contains(i),
                onSelected: _answered || _orderPicked.contains(i)
                    ? null
                    : (_) => setState(() => _orderPicked.add(i)),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _answered || _orderPicked.isEmpty
                    ? null
                    : () => setState(() => _orderPicked.clear()),
                child: Text(context.tr('retry')),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: _answered || _orderPicked.length != words.length
                    ? null
                    : () => _finish(
                        pickedWords.join(' ') == words.join(' '),
                        words.join(' '),
                      ),
                child: Text(context.tr('exCheck')),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _listen(BuildContext context, String code) {
    final idx = lesson.phrases.length > 4 ? 4 : 0;
    final target = lesson.phrases[idx];
    final options = <Phrase>[target];
    for (var i = 0; options.length < 3 && i < lesson.phrases.length; i++) {
      final p = lesson.phrases[(idx + 1 + i) % lesson.phrases.length];
      if (p.gloss(code) != target.gloss(code) &&
          !options.any((o) => o.gloss(code) == p.gloss(code))) {
        options.add(p);
      }
    }
    options.shuffle(Random(stableHash([_salt, lesson.id, 'listen'])));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: FilledButton.icon(
            icon: const Icon(Icons.volume_up_rounded),
            label: Text(context.tr('listen')),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              final unavailable = context.tr('ttsUnavailable');
              final ok = await ArabicTts.speak(target.ar);
              if (!ok && mounted) {
                // No Arabic voice: say so and show the transliteration
                // instead of leaving a silent, impossible exercise.
                setState(() => _listenFallback = true);
                messenger.showSnackBar(SnackBar(content: Text(unavailable)));
              }
            },
          ),
        ),
        if (_listenFallback) ...[
          const SizedBox(height: 12),
          Text(
            target.tr,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontStyle: FontStyle.italic),
          ),
        ],
        const SizedBox(height: 20),
        for (final o in options)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton(
              onPressed: _answered
                  ? null
                  : () => _finish(
                      o.gloss(code) == target.gloss(code),
                      target.gloss(code),
                    ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(o.gloss(code)),
              ),
            ),
          ),
      ],
    );
  }

  Widget _writeEx(BuildContext context, String code) {
    final idx = lesson.phrases.length > 7 ? 7 : lesson.phrases.length - 1;
    final target = lesson.phrases[idx];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr('exWrite', {'n': target.gloss(code)}),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _write,
          enabled: !_answered,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          onSubmitted: (_) {
            if (!_answered) {
              _finish(
                _normalize(_write.text) == _normalize(target.ar),
                target.ar,
              );
            }
          },
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _answered
              ? null
              : () => _finish(
                  _normalize(_write.text) == _normalize(target.ar),
                  target.ar,
                ),
          child: Text(context.tr('exCheck')),
        ),
      ],
    );
  }
}
