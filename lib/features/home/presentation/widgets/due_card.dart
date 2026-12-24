import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../practice/domain/practice_book.dart';
import '../../../practice/presentation/widgets/practice_tile.dart';

/// Points to today's reviews. Only shown when there are some.
class DueCard extends StatelessWidget {
  const DueCard({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(Space.lg),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: Space.md,
      runSpacing: Space.sm,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.md,
          children: [
            Icon(Icons.event_repeat_rounded, color: context.colors.accent),
            Flexible(
              child: Text(
                count == 1
                    ? '1 item ready to review'
                    : '$count items ready to review',
                style: context.text.titleMedium,
              ),
            ),
          ],
        ),
        FilledButton.tonal(
          onPressed: () => startPractice(context, PracticeMode.review),
          child: const Text('Review'),
        ),
      ],
    ),
  );
}
