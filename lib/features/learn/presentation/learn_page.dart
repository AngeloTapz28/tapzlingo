import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/widgets/page_scroll.dart';
import '../domain/course.dart';
import 'places/journey.dart';
import 'widgets/learn_scaffolding.dart';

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

  final _current = GlobalKey();

  @override
  void initState() {
    super.initState();
    _showCurrent();
  }

  @override
  void didUpdateWidget(_LearnView old) {
    super.didUpdateWidget(old);
    if (old.course.current?.id != widget.course.current?.id) _showCurrent();
  }

  /// Brings the next lesson into view, unless it already is.
  void _showCurrent() => SchedulerBinding.instance.addPostFrameCallback((_) {
    final lesson = _current.currentContext;
    if (lesson == null || !lesson.mounted) return;
    // The first lesson of a stage is near the top, where the page begins.
    final course = widget.course;
    final first = course.unitsIn(course.currentUnit.stage).first.lessons.first;
    if (course.current?.id == first.id) return;
    final box = lesson.findRenderObject()! as RenderBox;
    final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
    // The bar with the sections takes up the last part of a phone.
    if (bottom > 0 && bottom < MediaQuery.sizeOf(lesson).height - 100) return;
    Scrollable.ensureVisible(lesson, alignment: 0.6);
  });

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
        Journey(
          // A new place comes with its own movement.
          key: ValueKey(unit.id),
          unit: unit,
          currentId: course.current?.id,
          currentKey: _current,
          onOpen: (lesson) => context.go('/learn/lesson/${lesson.id}'),
        ),
    ];
    final size = ScreenSize.of(context);
    final twoColumns = size == ScreenSize.expanded;

    return PageScroll(
      maxWidth: twoColumns ? 1080 : 600,
      // On a phone the places reach the edges and follow one another.
      footer: size == ScreenSize.compact ? Column(children: cards) : null,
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
                    side: BorderSide(color: context.colors.ink, width: 2),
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
              Wrap(
                children: [
                  for (final (label, path, icon) in [
                    (reference, path, icon),
                    ('Stories', '/learn/stories', Icons.auto_stories_rounded),
                    (
                      'Travel book',
                      '/learn/travel-book',
                      Icons.approval_rounded,
                    ),
                  ])
                    TextButton.icon(
                      // All three fit in one row on a phone.
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        iconSize: 18,
                      ),
                      onPressed: () => context.go(path),
                      icon: Icon(icon),
                      label: Text(label),
                    ),
                ],
              ),
            ],
          ),
          if (size != ScreenSize.compact) const SizedBox(height: Space.md),
          if (twoColumns)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _column(cards, 0, 2)),
                const SizedBox(width: Space.lg),
                Expanded(child: _column(cards, 1, 2)),
              ],
            )
          else if (size == ScreenSize.medium)
            _column(cards, 0, 1),
        ],
      ),
    );
  }

  /// Every [step]th card from [start]: reading order runs left to right.
  static Widget _column(List<Widget> cards, int start, int step) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.lg,
    children: [
      for (var i = start; i < cards.length; i += step) _Framed(cards[i]),
    ],
  );
}

/// A place as a picture with a pen line around it.
class _Framed extends StatelessWidget {
  const _Framed(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(Corner.hero),
      border: Border.all(color: context.colors.ink, width: 3),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(Corner.hero),
      child: child,
    ),
  );
}
