import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../audio/presentation/tap_to_hear.dart';
import '../../../learn/domain/course.dart';
import '../../../learn/presentation/widgets/lesson_symbol.dart';
import '../../../learn/presentation/widgets/yolk_path.dart';

/// The learning journey through the current unit.
class JourneyCard extends StatelessWidget {
  const JourneyCard({required this.course, super.key});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final unit = course.currentUnit;
    return AppCard(
      title: 'Unit ${unit.number}: ${unit.title}',
      action: TextButton(
        onPressed: () => context.go('/learn'),
        child: const Text('See all'),
      ),
      child: YolkPath(
        lessons: unit.lessons,
        currentId: course.current?.id,
        onOpen: (lesson) => context.go('/learn/lesson/${lesson.id}'),
      ),
    );
  }
}

class UpcomingCard extends StatelessWidget {
  const UpcomingCard({required this.lessons, super.key});

  final List<Lesson> lessons;

  @override
  Widget build(BuildContext context) => AppCard(
    title: 'Coming up',
    child: lessons.isEmpty
        ? Text(
            'No more lessons after this one.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.textMuted,
            ),
          )
        : Column(
            children: [
              for (final lesson in lessons) _UpcomingRow(lesson: lesson),
            ],
          ),
  );
}

class _UpcomingRow extends StatelessWidget {
  const _UpcomingRow({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(Corner.control),
    onTap: () => context.go('/learn/lesson/${lesson.id}'),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.sm),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.colors.muted,
              borderRadius: BorderRadius.circular(Corner.control),
            ),
            child: LessonSymbol(lesson: lesson, size: 22),
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lesson.title, style: context.text.titleMedium),
                Text(
                  lesson.subtitle,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: context.colors.textMuted),
        ],
      ),
    ),
  );
}

class RecentCard extends StatelessWidget {
  const RecentCard({required this.items, super.key});

  final List<LearnedItem> items;

  @override
  Widget build(BuildContext context) => AppCard(
    title: 'Recently learned',
    child: items.isEmpty
        ? Text(
            'Characters and words you learn will collect here, ready to '
            'look back on.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.textMuted,
            ),
          )
        : Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final item in items)
                HearableTile(
                  japanese: item.speech,
                  label: '${item.japanese}, ${item.meaning}',
                  color: context.colors.primarySoft,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Corner.control),
                  ),
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 56),
                    padding: const EdgeInsets.all(Space.sm),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(item.japanese, style: AppType.japanese(24)),
                        Text(
                          item.shortMeaning,
                          style: context.text.labelMedium,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
  );
}
