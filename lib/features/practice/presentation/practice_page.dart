import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/local_date.dart';
import '../../../core/widgets/page_scroll.dart';
import '../../../core/widgets/status_views.dart';
import '../../audio/data/audio_providers.dart';
import '../../audio/domain/speech_player.dart';
import '../../learn/data/drift_curriculum_repository.dart';
import '../../learn/domain/course.dart';
import '../../writing/data/stroke_repository.dart';
import '../data/drift_review_repository.dart';
import '../domain/practice_book.dart';
import '../domain/speed_round.dart';
import 'widgets/finished_lessons_card.dart';
import 'widgets/memory_card.dart';
import 'widgets/practice_tile.dart';
import 'widgets/review_card.dart';
import 'widgets/speed_card.dart';

class PracticePage extends ConsumerWidget {
  const PracticePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final book = ref.watch(practiceBookProvider);
    final course = ref.watch(courseProvider);
    if (book.hasError || course.hasError) {
      return MessageView(
        title: 'Practice could not be loaded',
        message: 'Nothing you have learned is lost. Try loading it again.',
        actionLabel: 'Try again',
        onAction: () => ref
          ..invalidate(reviewsProvider)
          ..invalidate(courseProvider),
      );
    }
    if (!book.hasValue || !course.hasValue) return const PageSkeleton();
    if (book.requireValue.entries.isEmpty) {
      return MessageView(
        title: 'Finish a lesson first',
        message:
            'The characters and words you learn will be waiting here to '
            'practice.',
        actionLabel: 'See lessons',
        onAction: () => context.go('/learn'),
      );
    }
    return _PracticeView(
      book: book.requireValue,
      course: course.requireValue,
      today: ref.watch(todayProvider),
      speech: ref.watch(activeSpeechProvider).value ?? SpeechCoverage.silent,
      strokes: ref.watch(strokeBookProvider).value ?? const {},
    );
  }
}

class _PracticeView extends StatelessWidget {
  const _PracticeView({
    required this.book,
    required this.course,
    required this.today,
    required this.speech,
    required this.strokes,
  });

  final PracticeBook book;
  final Course course;
  final LocalDate today;
  final SpeechCoverage speech;
  final StrokeBook strokes;

  Widget _tile(PracticeMode mode) {
    final count = book
        .available(
          mode,
          today,
          canSay: speech.canSay,
          canWrite: strokes.containsKey,
        )
        .length;
    final silent = mode == PracticeMode.listening && count == 0;
    return PracticeTile(
      mode: mode,
      isOpen: count > 0 && !silent,
      detail: silent
          ? 'Needs a Japanese voice. See Settings'
          : switch (mode) {
              PracticeMode.mistakes => switch (count) {
                0 => 'No mistakes to fix',
                1 => '1 to fix',
                _ => '$count to fix',
              },
              PracticeMode.flashcards => 'Flip and check yourself',
              PracticeMode.listening => 'Hear it, then find it',
              PracticeMode.writing when count > 0 => 'Draw it from memory',
              PracticeMode.grammar ||
              PracticeMode.conversations when count > 0 => '$count sentences',
              _ => count == 0 ? 'None learned yet' : '$count learned',
            },
    );
  }

  @override
  Widget build(BuildContext context) {
    final columns = switch (ScreenSize.of(context)) {
      ScreenSize.compact => 2,
      _ => 3,
    };
    final tiles = [
      for (final mode in PracticeMode.values)
        if (mode != PracticeMode.review) _tile(mode),
    ];
    final memory = MemoryCard(book: book);
    final lessons = FinishedLessonsCard(course: course);
    return PageScroll(
      maxWidth: 960,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          Semantics(
            header: true,
            child: Text('Practice', style: context.text.headlineMedium),
          ),
          ReviewCard(book: book, today: today),
          SpeedCard(canPlay: SpeedDeck(book, Random()).canPlay),
          for (var row = 0; row < tiles.length; row += columns)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Space.lg,
                children: [
                  // Blanks keep a short last row in line with the others.
                  for (var i = row; i < row + columns; i++)
                    Expanded(
                      child: i < tiles.length
                          ? tiles[i]
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
          if (columns == 2) ...[
            memory,
            lessons,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.lg,
              children: [
                Expanded(child: memory),
                Expanded(child: lessons),
              ],
            ),
        ],
      ),
    );
  }
}
