import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_theme.dart';
import '../../../core/design/tokens.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_scroll.dart';
import '../../audio/data/audio_providers.dart';
import '../../audio/presentation/speak_button.dart';
import '../../audio/presentation/tap_to_hear.dart';
import '../domain/course.dart';
import 'widgets/learn_scaffolding.dart';

/// One place in the chart: a character, or a mark such as small っ.
class _Entry {
  _Entry.kana(this.lesson, Kana kana)
    : character = kana.character,
      reading = kana.romaji,
      speech = kana.character,
      example = null;

  /// A mark has no sound of its own, so it is heard in a word.
  _Entry.mark(this.lesson, SoundPoint point)
    : character = point.symbol,
      reading = point.meaning,
      speech = point.words.first.japanese,
      example = point.words.first.japanese;

  final Lesson lesson;
  final String character;
  final String reading;
  final String speech;
  final String? example;
}

/// The traditional five-column character table. Choosing a character says it
/// and offers its lesson.
class ChartPage extends ConsumerStatefulWidget {
  const ChartPage({super.key});

  @override
  ConsumerState<ChartPage> createState() => _ChartPageState();
}

class _ChartPageState extends ConsumerState<ChartPage> {
  static const _scripts = [Stage.hiragana, Stage.katakana];

  Stage? _picked;
  _Entry? _chosen;

  void _choose(_Entry entry) {
    setState(() => _chosen = entry);
    sayIfPossible(ref, entry.speech);
  }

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
      final canHear =
          ref.watch(activeSpeechProvider).value?.canSay('あ') ?? false;
      final chosen = _chosen;
      final page = PageScroll(
        maxWidth: both ? 1080 : 560,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BackToLessons(),
            const SizedBox(height: Space.sm),
            Text('Character chart', style: context.text.headlineMedium),
            const SizedBox(height: Space.xs),
            Text(
              'Characters you have learned are green. Choose one to '
              '${canHear ? 'hear it or open' : 'open'} its lesson.',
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
                        child: _Table(
                          units: course.unitsIn(option),
                          chosen: chosen?.character,
                          onChoose: _choose,
                        ),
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
                onSelectionChanged: (picked) => setState(() {
                  _picked = picked.first;
                  _chosen = null;
                }),
              ),
              const SizedBox(height: Space.lg),
              AppCard(
                padding: const EdgeInsets.all(Space.md),
                child: _Table(
                  units: course.unitsIn(script),
                  chosen: chosen?.character,
                  onChoose: _choose,
                ),
              ),
            ],
          ],
        ),
      );
      return Column(
        children: [
          Expanded(child: page),
          if (chosen != null) _ChosenBar(entry: chosen),
        ],
      );
    },
  );
}

/// What was chosen, kept in view below the table.
class _ChosenBar extends StatelessWidget {
  const _ChosenBar({required this.entry});

  final _Entry entry;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.textMuted,
    );
    return Material(
      color: context.colors.surface,
      shape: Border(top: BorderSide(color: context.colors.line)),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.lg,
                vertical: Space.md,
              ),
              child: SizedBox(
                width: double.infinity,
                // Large text puts the buttons on a line of their own.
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
                        Text(entry.character, style: AppType.japanese(36)),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.reading,
                                style: context.text.titleMedium,
                              ),
                              Text(
                                entry.example == null
                                    ? entry.lesson.title
                                    : 'As in ${entry.example}',
                                style: muted,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: Space.sm,
                      children: [
                        SpeakButton(japanese: entry.speech),
                        Flexible(
                          child: FilledButton(
                            onPressed: () =>
                                context.go('/learn/lesson/${entry.lesson.id}'),
                            child: const Text('Open lesson'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Table extends StatelessWidget {
  const _Table({
    required this.units,
    required this.chosen,
    required this.onChoose,
  });

  final List<CourseUnit> units;
  final String? chosen;
  final ValueChanged<_Entry> onChoose;

  Widget _cell(_Entry entry) => _Cell(
    entry: entry,
    isChosen: entry.character == chosen,
    onTap: () => onChoose(entry),
  );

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
                      : _cell(_Entry.kana(entry.$1, entry.$2)),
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
              Expanded(child: _cell(_Entry.mark(lesson, point))),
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
    required this.entry,
    required this.isChosen,
    required this.onTap,
  });

  final _Entry entry;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final _Entry(:lesson, :character, :reading) = entry;
    return Semantics(
      button: true,
      selected: isChosen,
      label:
          '$character, $reading'
          '${lesson.isComplete ? ', learned' : ''}',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: lesson.isComplete ? colors.primarySoft : colors.muted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Corner.control),
          side: isChosen
              ? BorderSide(color: colors.primary, width: 2)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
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
}
