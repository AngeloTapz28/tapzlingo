import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../learn/domain/course.dart';

/// The newest finished lessons, ready to play again.
class FinishedLessonsCard extends StatelessWidget {
  const FinishedLessonsCard({required this.course, super.key});

  static const _shown = 4;

  final Course course;

  @override
  Widget build(BuildContext context) {
    final finished = course.lessons.where((l) => l.isComplete).toList();
    return AppCard(
      title: 'Finished lessons',
      action: TextButton(
        onPressed: () => context.go('/learn'),
        child: const Text('See all'),
      ),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, Space.sm),
      child: Column(
        children: [
          for (final lesson in finished.reversed.take(_shown))
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(lesson.title, style: context.text.titleMedium),
              subtitle: Text(
                lesson.preview,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
              trailing: const Icon(Icons.replay_rounded),
              onTap: () => context.push('/play/${lesson.id}'),
            ),
        ],
      ),
    );
  }
}
