import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/comic.dart';
import '../../../../core/widgets/section_page.dart';
import '../../../audio/presentation/speak_button.dart';
import '../../domain/course.dart';
import '../places/place.dart';
import '../widgets/learn_scaffolding.dart';
import 'unit_stamp.dart';

/// Every place on the way, with a stamp for each one that is finished.
class TravelBookPage extends StatelessWidget {
  const TravelBookPage({super.key});

  @override
  Widget build(BuildContext context) => CourseLoader(
    builder: (context, course) {
      final units = course.units;
      final earned = units.where((unit) => unit.isComplete).length;
      return SectionPage(
        title: 'Travel book',
        backLabel: 'All lessons',
        backPath: '/learn',
        children: [
          Text(
            earned == 0
                ? 'Finish every lesson of a place to get its stamp, as '
                      'travellers do at stations in Japan.'
                : '$earned of ${units.length} stamps collected',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.textMuted,
            ),
          ),
          for (final stage in Stage.values)
            if (course.unitsIn(stage) case final units when units.isNotEmpty)
              _Spread(stage: stage, units: units),
        ],
      );
    },
  );
}

/// The stamps of one stage, on the paper of the book.
class _Spread extends StatelessWidget {
  const _Spread({required this.stage, required this.units});

  final Stage stage;
  final List<CourseUnit> units;

  @override
  Widget build(BuildContext context) => AppCard(
    title: stage.label,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 150).floor().clamp(2, 5);
        final width =
            (constraints.maxWidth - Space.md * (columns - 1)) / columns;
        return Wrap(
          spacing: Space.md,
          runSpacing: Space.md,
          children: [
            for (final unit in units)
              SizedBox(
                width: width.floorToDouble(),
                child: _Slot(unit: unit),
              ),
          ],
        );
      },
    ),
  );
}

class _Slot extends StatelessWidget {
  const _Slot({required this.unit});

  final CourseUnit unit;

  @override
  Widget build(BuildContext context) {
    final isEarned = unit.isComplete;
    final next = unit.lessons.where((lesson) => !lesson.isComplete).firstOrNull;
    return Semantics(
      button: true,
      label: isEarned
          ? 'Unit ${unit.number}: ${unit.title}, stamp collected'
          : 'Unit ${unit.number}: ${unit.title}, ${unit.completed} of '
                '${unit.lessons.length} lessons finished',
      excludeSemantics: true,
      child: Material(
        color: stampPaper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Corner.control),
          side: BorderSide(
            color: isEarned ? context.colors.ink : const Color(0xFFE4DAC4),
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => next == null
              ? showDialog<void>(
                  context: context,
                  builder: (_) => _StampDialog(unit: unit),
                )
              : context.go('/learn/lesson/${next.id}'),
          child: Padding(
            padding: const EdgeInsets.all(Space.sm),
            child: Column(
              children: [
                if (isEarned)
                  UnitStamp(unit: unit, size: 108, day: unit.finishedOn)
                else
                  EmptyStamp(unit: unit, size: 108),
                const SizedBox(height: Space.xs),
                Text(
                  unit.title,
                  textAlign: TextAlign.center,
                  style: context.text.titleSmall?.copyWith(
                    color: AppColors.onWarm,
                  ),
                ),
                Text(
                  isEarned
                      ? stampName(sceneryOf(unit.id, unit.number).place).$3
                      : '${unit.completed} of ${unit.lessons.length} lessons',
                  textAlign: TextAlign.center,
                  style: context.text.labelMedium?.copyWith(
                    color: const Color(0xFF6B6250),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A stamp up close, with the name of its place to hear.
class _StampDialog extends StatelessWidget {
  const _StampDialog({required this.unit});

  final CourseUnit unit;

  @override
  Widget build(BuildContext context) {
    final (name, reading, english) = stampName(
      sceneryOf(unit.id, unit.number).place,
    );
    final day = unit.finishedOn;
    return AlertDialog(
      scrollable: true,
      title: Text('Unit ${unit.number}: ${unit.title}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StampPress(
            child: Container(
              padding: const EdgeInsets.all(Space.lg),
              decoration: comicBox(context, color: stampPaper),
              child: UnitStamp(unit: unit, size: 200, day: day),
            ),
          ),
          const SizedBox(height: Space.lg),
          Text(name, style: AppType.japanese(26, color: context.colors.text)),
          Text('$reading, $english', style: context.text.bodyLarge),
          SpeakButton(japanese: reading, canSlow: false),
          if (day != null)
            Text(
              'Collected on ${MaterialLocalizations.of(context).formatMediumDate(DateTime(day.year, day.month, day.day))}',
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.textMuted,
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

/// Comes down like a stamp and gives a little when it lands.
class StampPress extends StatelessWidget {
  const StampPress({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: context.motion(Motion.reward),
    builder: (_, value, child) => Opacity(
      opacity: (value * 3).clamp(0, 1),
      child: Transform.scale(
        scale: 1 + 0.7 * (1 - Curves.bounceOut.transform(value)),
        child: child,
      ),
    ),
    child: child,
  );
}

/// Tells the learner about the stamp they have just earned.
class NewStampCard extends StatelessWidget {
  const NewStampCard({required this.unit, super.key});

  final CourseUnit unit;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: comicBox(context, color: stampPaper),
      child: Row(
        spacing: Space.lg,
        children: [
          StampPress(
            child: UnitStamp(unit: unit, size: 104, day: unit.finishedOn),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'New stamp!',
                  style: context.text.titleLarge?.copyWith(
                    color: AppColors.onWarm,
                  ),
                ),
                Text(
                  'You finished “${unit.title}”. It is in your travel book.',
                  style: context.text.bodyMedium?.copyWith(
                    color: AppColors.onWarm,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
