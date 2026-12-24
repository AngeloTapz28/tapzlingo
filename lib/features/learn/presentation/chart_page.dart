import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_theme.dart';
import '../../../core/design/tokens.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_scroll.dart';
import '../domain/course.dart';
import 'widgets/learn_scaffolding.dart';

/// The traditional five-column character table.
class ChartPage extends StatefulWidget {
  const ChartPage({super.key});

  @override
  State<ChartPage> createState() => _ChartPageState();
}

class _ChartPageState extends State<ChartPage> {
  static const _scripts = [Stage.hiragana, Stage.katakana];

  Stage? _picked;

  @override
  Widget build(BuildContext context) => CourseLoader(
    builder: (context, course) {
      // Wide screens fit both tables, so there is nothing to choose.
      final both = ScreenSize.of(context) == ScreenSize.expanded;
      final script =
          _picked ??
          (course.currentUnit.stage == Stage.katakana
              ? Stage.katakana
              : Stage.hiragana);
      return PageScroll(
        maxWidth: both ? 1080 : 560,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BackToLessons(),
            const SizedBox(height: Space.sm),
            Text('Character chart', style: context.text.headlineMedium),
            const SizedBox(height: Space.xs),
            Text(
              'Characters you have learned are green. Choose one to open its '
              'lesson.',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.textMuted,
              ),
            ),
            const SizedBox(height: Space.xl),
            if (both)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Space.lg,
                children: [
                  for (final option in _scripts)
                    Expanded(
                      child: AppCard(
                        title: option.label,
                        child: _Table(units: course.unitsIn(option)),
                      ),
                    ),
                ],
              )
            else ...[
              SegmentedButton<Stage>(
                showSelectedIcon: false,
                segments: [
                  for (final option in _scripts)
                    ButtonSegment(value: option, label: Text(option.label)),
                ],
                selected: {script},
                onSelectionChanged: (picked) =>
                    setState(() => _picked = picked.first),
              ),
              const SizedBox(height: Space.lg),
              AppCard(
                padding: const EdgeInsets.all(Space.md),
                child: _Table(units: course.unitsIn(script)),
              ),
            ],
          ],
        ),
      );
    },
  );
}

class _Table extends StatelessWidget {
  const _Table({required this.units});

  final List<CourseUnit> units;

  List<(Lesson, Kana)> _of(KanaKind kind) => [
    for (final unit in units)
      for (final lesson in unit.lessons)
        for (final kana in lesson.kana)
          if (kana.kind == kind) (lesson, kana),
  ];

  /// Small っ and long ー have no reading, so no place among the vowels.
  List<(Lesson, SoundPoint)> get _marks => [
    for (final unit in units)
      for (final lesson in unit.lessons)
        if (lesson.sound case final point?) (lesson, point),
  ];

  /// Rows placed by vowel: や ゆ よ belong under a, u and o. Combined sounds
  /// only ever use those three, so they get a narrower table.
  static List<List<(Lesson, Kana)?>> _rows(
    List<(Lesson, Kana)> entries,
    String vowels,
  ) {
    final rows = <List<(Lesson, Kana)?>>[];
    var lastColumn = vowels.length;
    for (final entry in entries) {
      final vowel = RegExp('[aiueo]').firstMatch(entry.$2.romaji)?[0];
      // ん has no vowel and takes a row of its own.
      final column = vowel == null ? 0 : vowels.indexOf(vowel);
      if (column <= lastColumn) rows.add(List.filled(vowels.length, null));
      rows.last[column] = entry;
      lastColumn = column;
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.sm,
    children: [
      for (final kind in KanaKind.values) ...[
        if (kind != KanaKind.basic) _Heading(kind.label),
        for (final row in _rows(
          _of(kind),
          kind == KanaKind.combined ? 'auo' : 'aiueo',
        ))
          Row(
            spacing: Space.sm,
            children: [
              for (final entry in row)
                Expanded(
                  child: entry == null
                      ? const SizedBox.shrink()
                      : _Cell(
                          lesson: entry.$1,
                          character: entry.$2.character,
                          reading: entry.$2.romaji,
                        ),
                ),
            ],
          ),
      ],
      if (_marks.isNotEmpty) ...[
        const _Heading('Silent and long marks'),
        Row(
          spacing: Space.sm,
          children: [
            for (final (lesson, point) in _marks)
              Expanded(
                child: _Cell(
                  lesson: lesson,
                  character: point.symbol,
                  reading: point.meaning,
                ),
              ),
          ],
        ),
      ],
    ],
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.lg),
    child: Semantics(
      header: true,
      child: Text(text, style: context.text.titleMedium),
    ),
  );
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.lesson,
    required this.character,
    required this.reading,
  });

  final Lesson lesson;
  final String character;
  final String reading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label:
          '$character, $reading'
          '${lesson.isComplete ? ', learned' : ''}',
      excludeSemantics: true,
      onTap: () => _open(context),
      child: Material(
        color: lesson.isComplete ? colors.primarySoft : colors.muted,
        borderRadius: BorderRadius.circular(Corner.control),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Space.sm),
            child: Column(
              children: [
                Text(
                  character,
                  textScaler: TextScaler.noScaling,
                  style: AppType.japanese(28),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(reading, style: context.text.labelMedium),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context) => context.go('/learn/lesson/${lesson.id}');
}
