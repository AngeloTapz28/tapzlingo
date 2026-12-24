import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_scroll.dart';
import '../../../core/widgets/progress_bar.dart';
import '../domain/course.dart';
import 'widgets/learn_scaffolding.dart';
import 'widgets/yolk_path.dart';

class LearnPage extends StatelessWidget {
  const LearnPage({super.key});

  @override
  Widget build(BuildContext context) =>
      CourseLoader(builder: (_, course) => _LearnView(course: course));
}

class _LearnView extends StatefulWidget {
  const _LearnView({required this.course});

  final Course course;

  @override
  State<_LearnView> createState() => _LearnViewState();
}

class _LearnViewState extends State<_LearnView> {
  /// Null until the learner picks one: follow their progress until then.
  Stage? _picked;

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final stage = _picked ?? course.currentUnit.stage;
    final units = course.unitsIn(stage);
    final lessons = [for (final unit in units) ...unit.lessons];
    final done = lessons.where((lesson) => lesson.isComplete).length;
    final (reference, path, icon) = switch (stage) {
      Stage.words || Stage.grammar || Stage.kanji || Stage.conversations => (
        'Word list',
        '/learn/words',
        Icons.search_rounded,
      ),
      Stage.hiragana || Stage.katakana => (
        'Character chart',
        '/learn/chart',
        Icons.grid_view_rounded,
      ),
    };

    final cards = [
      for (final unit in units)
        _UnitCard(unit: unit, currentId: course.current?.id),
    ];
    final twoColumns = ScreenSize.of(context) == ScreenSize.expanded;

    return PageScroll(
      maxWidth: twoColumns ? 1080 : 720,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Learn', style: context.text.headlineMedium),
          const SizedBox(height: Space.lg),
          // Six stages only fit side by side on a wide screen.
          if (!twoColumns)
            Wrap(
              spacing: Space.sm,
              children: [
                for (final option in Stage.values)
                  ChoiceChip(
                    label: Text(option.label),
                    showCheckmark: false,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    selected: option == stage,
                    onSelected: (_) => setState(() => _picked = option),
                  ),
              ],
            )
          else
            SegmentedButton<Stage>(
              showSelectedIcon: false,
              segments: [
                for (final option in Stage.values)
                  ButtonSegment(value: option, label: Text(option.label)),
              ],
              selected: {stage},
              onSelectionChanged: (picked) =>
                  setState(() => _picked = picked.first),
            ),
          const SizedBox(height: Space.sm),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '$done of ${lessons.length} lessons finished',
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
              TextButton.icon(
                onPressed: () => context.go(path),
                icon: Icon(icon),
                label: Text(reference),
              ),
            ],
          ),
          const SizedBox(height: Space.md),
          if (twoColumns)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _column(cards, 0, 2)),
                const SizedBox(width: Space.lg),
                Expanded(child: _column(cards, 1, 2)),
              ],
            )
          else
            _column(cards, 0, 1),
        ],
      ),
    );
  }

  /// Every [step]th card from [start]: reading order runs left to right.
  static Widget _column(List<Widget> cards, int start, int step) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.lg,
    children: [for (var i = start; i < cards.length; i += step) cards[i]],
  );
}

class _UnitCard extends StatelessWidget {
  const _UnitCard({required this.unit, required this.currentId});

  final CourseUnit unit;
  final String? currentId;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Unit ${unit.number}: ${unit.title}',
            style: context.text.titleLarge,
          ),
        ),
        Text(
          unit.subtitle,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.textMuted,
          ),
        ),
        const SizedBox(height: Space.md),
        ProgressBar(
          value: unit.completed / unit.lessons.length,
          label:
              '${unit.completed} of ${unit.lessons.length} '
              'lessons finished in unit ${unit.number}',
        ),
        const SizedBox(height: Space.lg),
        YolkPath(
          axis: Axis.vertical,
          lessons: unit.lessons,
          currentId: currentId,
          onOpen: (lesson) => context.go('/learn/lesson/${lesson.id}'),
        ),
      ],
    ),
  );
}
