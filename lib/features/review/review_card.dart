import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/review/review_store.dart';
import '../../core/state/app_state.dart';

/// Home card: due count and answer tally. Opens the review page.
class ReviewCard extends ConsumerStatefulWidget {
  const ReviewCard({super.key});

  @override
  ConsumerState<ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends ConsumerState<ReviewCard> {
  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(prefsProvider);
    final due = ReviewStore.dueCount(prefs);
    final total = ReviewStore.total(prefs);
    final right = ReviewStore.correct(prefs);
    return Card(
      key: const Key('review_card'),
      child: ListTile(
        leading: const Icon(Icons.replay_circle_filled_outlined),
        title: Text(context.tr('reviewCardTitle', {'n': '$due'})),
        subtitle: Text(
          total == 0
              ? context.tr('answersNone')
              : context.tr('answersTally', {'c': '$right', 't': '$total'}),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          await context.push('/review');
          if (mounted) setState(() {});
        },
      ),
    );
  }
}
