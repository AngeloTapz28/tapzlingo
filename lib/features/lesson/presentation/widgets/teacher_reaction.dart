import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/comic.dart';
import '../../../../core/widgets/hanamaru.dart';
import '../../../../core/widgets/teacher.dart';

/// Where the teacher fits without taking room from the question.
enum TeacherPlace {
  /// Next to the question, on wide windows.
  beside,

  /// Between the question and the answer bar, on tall phones.
  above,

  /// Only the face, inside the answer bar.
  bar;

  static TeacherPlace of(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (MediaQuery.textScalerOf(context).scale(10) > 13) return bar;
    if (size.width >= 1000 && size.height >= 560) return beside;
    return size.height >= 720 ? above : bar;
  }
}

/// The teacher looking over the answer bar with a word about the answer.
///
/// Decorative: the answer bar already says everything that matters, so screen
/// readers skip it.
class TeacherReaction extends StatelessWidget {
  const TeacherReaction({
    required this.isCorrect,
    required this.turn,
    required this.earnedFlower,
    super.key,
  });

  final bool isCorrect;

  /// Picks the word, so that the same one is not said every time.
  final int turn;
  final bool earnedFlower;

  static const _praise = [
    ('せいかい！', 'Correct!'),
    ('すごい！', 'Amazing!'),
    ('いいね！', 'Nice!'),
    ('やった！', 'You did it!'),
  ];
  static const _comfort = [
    ('だいじょうぶ！', 'It\'s okay!'),
    ('がんばって！', 'Keep going!'),
    ('つぎはできる！', 'Next time!'),
  ];
  static const _width = 92.0;
  static const _height = 92.0;

  @override
  Widget build(BuildContext context) {
    final words = isCorrect ? _praise : _comfort;
    final (japanese, english) = earnedFlower
        ? ('はなまる！', 'Full marks!')
        : words[turn % words.length];
    final beside = TeacherPlace.of(context) == TeacherPlace.beside;
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: context.motion(Motion.reward),
        builder: (_, value, _) {
          final flower = earnedFlower
              ? Transform.scale(
                  scale: Curves.easeOutBack.transform(value),
                  child: const Hanamaru(size: 76, color: AppColors.redPen),
                )
              : null;
          // The sound of a quiz show: a chime, or a shock.
          final sound = Transform.scale(
            scale: Curves.easeOutBack.transform(value),
            child: Transform.rotate(
              angle: -0.07,
              child: _Sound(
                isCorrect ? 'ピンポン！' : 'ガーン！',
                color: isCorrect ? context.colors.yolk : context.colors.wrong,
              ),
            ),
          );
          final bubble = Opacity(
            opacity: value,
            child: _Bubble(japanese: japanese, english: english),
          );
          // Cut off by the answer bar below.
          final teacher = ClipRect(
            child: SizedBox(
              width: _width,
              height: _height,
              child: OverflowBox(
                alignment: Alignment.topCenter,
                maxHeight: _width * Teacher.ratio,
                child: _move(
                  value,
                  Teacher(
                    width: _width,
                    mood: isCorrect ? Mood.happy : Mood.worried,
                  ),
                ),
              ),
            ),
          );
          if (beside) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              spacing: Space.sm,
              children: [flower ?? sound, bubble, teacher],
            );
          }
          return Center(
            heightFactor: 1,
            child: Container(
              height: _height,
              constraints: const BoxConstraints(maxWidth: 640),
              padding: const EdgeInsets.symmetric(horizontal: Space.lg),
              child: Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: flower ?? sound,
                    ),
                  ),
                  bubble,
                  const SizedBox(width: Space.sm),
                  teacher,
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// A hop for a right answer, and a tilt of the head for a wrong one.
  Widget _move(double value, Widget child) => isCorrect
      ? Transform.translate(
          offset: Offset(
            0,
            _height * (1 - Curves.easeOutBack.transform(value)) + 6,
          ),
          child: child,
        )
      : Transform.rotate(
          alignment: Alignment.bottomCenter,
          angle: -math.pi / 28 * Curves.easeOut.transform(value),
          child: child,
        );
}

/// Just the egg, as small as an icon.
class TeacherFace extends StatelessWidget {
  const TeacherFace({required this.mood, super.key});

  final Mood mood;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 48,
    child: ClipRect(
      child: OverflowBox(
        alignment: Alignment.topCenter,
        maxWidth: 78,
        maxHeight: 78 * Teacher.ratio,
        child: Teacher(width: 78, mood: mood),
      ),
    ),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.japanese, required this.english});

  final String japanese;
  final String english;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: Space.md,
      vertical: Space.sm,
    ),
    decoration: BoxDecoration(
      color: context.colors.surface,
      border: Border.all(color: context.colors.ink, width: Comic.line),
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(Corner.control),
        topRight: Radius.circular(Corner.control),
        bottomLeft: Radius.circular(Corner.control),
        bottomRight: Radius.circular(4),
      ),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(japanese, style: AppType.japanese(17)),
        Text(
          english,
          style: context.text.labelMedium?.copyWith(
            color: context.colors.textMuted,
          ),
        ),
      ],
    ),
  );
}

class _Sound extends StatelessWidget {
  const _Sound(this.word, {required this.color});

  final String word;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: BurstPainter(fill: color, ink: context.colors.ink),
    child: SizedBox(
      width: 136,
      height: 78,
      child: Center(
        child: Text(
          word,
          style: AppType.japanese(
            17,
            color: color == context.colors.yolk
                ? AppColors.onWarm
                : context.colors.text,
          ),
        ),
      ),
    ),
  );
}
