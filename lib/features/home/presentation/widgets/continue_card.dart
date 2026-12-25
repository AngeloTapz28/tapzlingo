import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/comic.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../../../core/widgets/teacher.dart';
import '../../../learn/domain/course.dart';
import '../../../learn/presentation/places/backdrop.dart';
import '../../../learn/presentation/places/place.dart';

class ContinueCard extends StatelessWidget {
  const ContinueCard({
    required this.course,
    required this.hour,
    required this.isGoalReached,
    super.key,
  });

  final Course course;

  /// The hour of the day, which decides what the teacher is doing.
  final int hour;
  final bool isGoalReached;

  (Mood, Prop?) get _teacher => switch (hour) {
    >= 22 || < 5 => (Mood.sleepy, null),
    _ when isGoalReached => (Mood.thrilled, Prop.fan),
    < 10 => (Mood.wink, Prop.tea),
    _ => (Mood.happy, null),
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lesson = course.current;
    final total = course.lessons.length;
    final muted = AppColors.onHero.withValues(alpha: 0.86);
    final unit = course.currentUnit;
    final (mood, prop) = _teacher;
    final picture = Stack(
      children: [
        Positioned.fill(
          child: PlaceView(scenery: sceneryOf(unit.id, unit.number)),
        ),
        // Cut off by the edge below.
        Positioned(
          right: Space.lg,
          bottom: -14,
          child: Teacher(width: 104, mood: mood, prop: prop),
        ),
      ],
    );
    final text = Padding(
      padding: const EdgeInsets.all(Space.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            lesson == null ? 'Every lesson finished!' : lesson.title,
            style: context.text.headlineMedium?.copyWith(
              color: AppColors.onHero,
            ),
          ),
          const SizedBox(height: Space.xs),
          Text(
            lesson == null ? 'You finished ${course.title}.' : lesson.subtitle,
            style: context.text.bodyLarge?.copyWith(color: muted),
          ),
          if (lesson != null) ...[
            const SizedBox(height: Space.md),
            Text(
              lesson.preview,
              style: AppType.japanese(28, color: colors.yolk),
            ),
          ],
          const SizedBox(height: Space.lg),
          Text(
            '${course.completed} of $total lessons finished',
            style: context.text.bodySmall?.copyWith(color: muted),
          ),
          const SizedBox(height: Space.sm),
          ProgressBar(
            value: course.progress,
            label: 'Course progress, ${course.completed} of $total',
            color: colors.yolk,
            track: AppColors.onHero.withValues(alpha: 0.22),
          ),
          const SizedBox(height: Space.lg),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: colors.yolk,
                foregroundColor: AppColors.onWarm,
              ),
              onPressed: () => lesson == null
                  ? context.go('/learn')
                  : context.push('/play/${lesson.id}'),
              icon: const Icon(Icons.arrow_forward_rounded),
              iconAlignment: IconAlignment.end,
              label: Text(
                lesson == null
                    ? 'See all lessons'
                    : course.completed == 0
                    ? 'Start learning'
                    : 'Continue learning',
              ),
            ),
          ),
        ],
      ),
    );
    return Container(
      decoration: comicBox(
        context,
        radius: Corner.hero,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.heroStart, colors.heroEnd],
        ),
      ),
      // Once more, over the edge of the picture.
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Corner.hero),
        border: Border.all(color: colors.ink, width: Comic.line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Corner.hero),
        child: LayoutBuilder(
          builder: (context, constraints) => constraints.maxWidth > 520
              ? Stack(
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                        right: constraints.maxWidth * 0.45,
                      ),
                      child: text,
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      bottom: 0,
                      width: constraints.maxWidth * 0.45,
                      child: picture,
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: 176, child: picture),
                    text,
                  ],
                ),
        ),
      ),
    );
  }
}
