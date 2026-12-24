import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_theme.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/page_scroll.dart';
import '../../../core/widgets/status_views.dart';
import '../../audio/presentation/speak_button.dart';
import '../../audio/presentation/tap_to_hear.dart';
import '../../gamification/domain/lesson_reward.dart';
import '../../lesson/presentation/widgets/dialogue_view.dart';
import '../domain/course.dart';
import 'widgets/kanji_card.dart';
import 'widgets/learn_scaffolding.dart';
import 'widgets/point_card.dart';
import 'widgets/word_card.dart';

/// What a lesson teaches, with the button that starts it.
class LessonPage extends StatelessWidget {
  const LessonPage({required this.lessonId, super.key});

  final String lessonId;

  @override
  Widget build(BuildContext context) => CourseLoader(
    builder: (context, course) {
      final lesson = course.lessonById(lessonId);
      if (lesson != null) return _LessonView(lesson: lesson);
      return MessageView(
        title: 'That lesson is not on the timetable',
        message: 'It may have moved. All lessons are listed under Learn.',
        actionLabel: 'See all lessons',
        onAction: () => context.go('/learn'),
      );
    },
  );
}

class _LessonView extends StatelessWidget {
  const _LessonView({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return PageScroll(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const BackToLessons(),
          const SizedBox(height: Space.sm),
          Text(lesson.title, style: context.text.headlineMedium),
          const SizedBox(height: Space.xs),
          Text(
            '${lesson.subtitle}. Worth '
            '${LessonReward.baseXp(lesson.xpReward, isRepeat: lesson.isComplete)} '
            'XP, and ${LessonReward.perfectXp} more without mistakes.',
            style: context.text.bodyLarge?.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: Space.lg),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: () => context.push('/play/${lesson.id}'),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(
                lesson.isComplete ? 'Practice again' : 'Start lesson',
              ),
            ),
          ),
          const SizedBox(height: Space.xl),
          if (lesson.grammar case final point?)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.md,
              children: [
                PointCard(point: point, examples: 0),
                for (final sentence in point.sentences)
                  AppCard(
                    padding: const EdgeInsets.all(Space.lg),
                    child: SentenceText(sentence: sentence.text),
                  ),
              ],
            )
          else if (lesson.sound case final point?)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.md,
              children: [
                PointCard(point: point),
                for (final word in point.words) _SoundWordCard(word: word),
              ],
            )
          else if (lesson.dialogue case final dialogue?)
            DialogueView(dialogue: dialogue)
          else if (lesson.kanji.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.md,
              children: [
                for (final kanji in lesson.kanji) KanjiCard(kanji: kanji),
              ],
            )
          else if (lesson.kana.isNotEmpty)
            Wrap(
              spacing: Space.md,
              runSpacing: Space.md,
              children: [for (final kana in lesson.kana) _KanaCard(kana: kana)],
            )
          else
            Column(
              spacing: Space.md,
              children: [for (final word in lesson.words) WordCard(word: word)],
            ),
        ],
      ),
    );
  }
}

class _SoundWordCard extends StatelessWidget {
  const _SoundWordCard({required this.word});

  final SoundWord word;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(Space.lg),
    child: Row(
      children: [
        Expanded(
          child: TapToHear(
            japanese: word.japanese,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(word.japanese, style: AppType.japanese(24)),
                Text(
                  word.romaji,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
                Text(word.english, style: context.text.titleSmall),
              ],
            ),
          ),
        ),
        SpeakButton(japanese: word.japanese),
      ],
    ),
  );
}

class _KanaCard extends StatelessWidget {
  const _KanaCard({required this.kana});

  final Kana kana;

  @override
  Widget build(BuildContext context) => HearableTile(
    japanese: kana.character,
    label: '${kana.character}, ${kana.romaji}',
    color: context.colors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Corner.card),
      side: BorderSide(color: context.colors.line),
    ),
    child: Container(
      width: 110,
      // One more all round for the border.
      padding: const EdgeInsets.symmetric(
        vertical: Space.lg + 1,
        horizontal: 1,
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(kana.character, style: AppType.japanese(64)),
          ),
          const SizedBox(height: Space.xs),
          Text(
            kana.romaji,
            style: context.text.titleMedium?.copyWith(
              color: context.colors.textMuted,
            ),
          ),
        ],
      ),
    ),
  );
}
