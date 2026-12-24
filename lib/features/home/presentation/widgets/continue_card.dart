import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../../learn/domain/course.dart';

class ContinueCard extends StatelessWidget {
  const ContinueCard({required this.course, super.key});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lesson = course.current;
    final total = course.lessons.length;
    final muted = AppColors.onHero.withValues(alpha: 0.86);
    return LayoutBuilder(
      builder: (context, constraints) {
        final mascotSize = constraints.maxWidth > 520 ? 196.0 : 104.0;
        return Container(
          padding: const EdgeInsets.all(Space.xl),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Corner.hero),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [colors.heroStart, colors.heroEnd],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lesson == null
                              ? 'Every lesson finished!'
                              : lesson.title,
                          style: context.text.headlineMedium?.copyWith(
                            color: AppColors.onHero,
                          ),
                        ),
                        const SizedBox(height: Space.xs),
                        Text(
                          lesson == null
                              ? 'You finished ${course.title}.'
                              : lesson.subtitle,
                          style: context.text.bodyLarge?.copyWith(color: muted),
                        ),
                        if (lesson != null) ...[
                          const SizedBox(height: Space.md),
                          Text(
                            lesson.preview,
                            style: AppType.japanese(28, color: colors.yolk),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: Space.lg),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Corner.hero),
                      border: Border.all(color: colors.yolk, width: 4),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(Corner.hero - 4),
                      child: Image.asset(
                        'assets/brand/mascot.png',
                        width: mascotSize,
                        height: mascotSize,
                        filterQuality: FilterQuality.medium,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ],
              ),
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
      },
    );
  }
}
