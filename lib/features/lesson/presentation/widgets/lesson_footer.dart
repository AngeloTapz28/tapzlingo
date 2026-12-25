import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/hanamaru.dart';
import '../../../../core/widgets/teacher.dart';
import '../../../audio/presentation/speak_button.dart';
import '../../domain/exercise.dart';
import 'teacher_reaction.dart';

/// The main button, joined by the verdict once an answer is checked.
class LessonFooter extends StatelessWidget {
  const LessonFooter({
    required this.label,
    required this.onPressed,
    this.grade,
    this.spoken,
    this.flowerFor,
    super.key,
  });

  /// Null hides the button, for exercises that finish by themselves.
  final String? label;
  final VoidCallback? onPressed;
  final Grade? grade;

  /// Japanese that can be heard along with the verdict.
  final String? spoken;

  /// How many right answers in a row have just earned a flower mark.
  final int? flowerFor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final grade = this.grade;
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(
        // Long explanations scroll instead of pushing the question away.
        maxHeight: MediaQuery.sizeOf(context).height * 0.5,
      ),
      color: grade == null
          ? null
          : grade.isCorrect
          ? colors.primarySoft
          : colors.accentSoft,
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (grade != null) ...[
                    Flexible(
                      child: SingleChildScrollView(
                        child: _Verdict(grade, spoken, flowerFor),
                      ),
                    ),
                    const SizedBox(height: Space.md),
                  ],
                  if (label != null)
                    FilledButton(onPressed: onPressed, child: Text(label!)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Verdict extends StatelessWidget {
  const _Verdict(this.grade, this.spoken, this.flowerFor);

  final Grade grade;
  final String? spoken;
  final int? flowerFor;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (TeacherPlace.of(context) == TeacherPlace.bar)
              TeacherFace(mood: grade.isCorrect ? Mood.happy : Mood.worried)
            else
              Icon(
                grade.isCorrect
                    ? Icons.check_circle_rounded
                    : Icons.lightbulb_rounded,
                color: context.colors.text,
              ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Text(
                grade.isCorrect ? 'Correct!' : grade.missTitle,
                style: context.text.titleLarge,
              ),
            ),
            if (spoken != null) SpeakButton(japanese: spoken!),
          ],
        ),
        if (flowerFor != null) ...[
          const SizedBox(height: Space.xs),
          Row(
            spacing: Space.sm,
            children: [
              const Hanamaru(size: 24, color: AppColors.redPen),
              Expanded(
                child: Text(
                  '$flowerFor in a row!',
                  style: context.text.titleMedium,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: Space.xs),
        Text(grade.solution, style: context.text.titleMedium),
        if (grade.explanation case final explanation?)
          Text(explanation, style: context.text.bodyMedium),
      ],
    ),
  );
}
