import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../core/widgets/comic.dart';
import '../../domain/practice_book.dart';
import 'practice_tile.dart';

/// What spaced repetition wants the learner to look at today.
class ReviewCard extends StatelessWidget {
  const ReviewCard({required this.book, required this.today, super.key});

  final PracticeBook book;
  final LocalDate today;

  String get _title => switch (book.dueCount(today)) {
    0 => 'All caught up!',
    1 => '1 item ready to review',
    final due => '$due items ready to review',
  };

  String get _detail {
    if (book.dueCount(today) > 0) {
      return 'Reviewing just before you forget is what makes it stick.';
    }
    final next = book.nextDue(today);
    if (next == null) return 'Finish another lesson to add more.';
    final (day, count) = next;
    final when = day == today.addDays(1)
        ? 'tomorrow'
        : 'in ${day.dayNumber - today.dayNumber} days';
    return 'Your next review is $when, with '
        '${count == 1 ? '1 item' : '$count items'}.';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(Space.xl),
      decoration: comicBox(
        context,
        radius: Corner.hero,
        gradient: LinearGradient(colors: [colors.heroStart, colors.heroEnd]),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _title,
            style: context.text.headlineSmall?.copyWith(
              color: AppColors.onHero,
            ),
          ),
          const SizedBox(height: Space.xs),
          Text(
            _detail,
            style: context.text.bodyLarge?.copyWith(
              color: AppColors.onHero.withValues(alpha: 0.86),
            ),
          ),
          if (book.dueCount(today) > 0) ...[
            const SizedBox(height: Space.lg),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.yolk,
                foregroundColor: AppColors.onWarm,
              ),
              onPressed: () => startPractice(context, PracticeMode.review),
              child: const Text('Start review'),
            ),
          ],
        ],
      ),
    );
  }
}
