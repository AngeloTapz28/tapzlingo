import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/hanamaru.dart';

enum DayMark { none, stamped, excused }

/// One day on an attendance card: a flower for a lesson, a note for a missed
/// day that was excused.
class DayStamp extends StatelessWidget {
  const DayStamp({
    required this.mark,
    required this.size,
    this.isToday = false,
    this.number,
    super.key,
  });

  final DayMark mark;
  final double size;
  final bool isToday;

  /// Shown on days without a mark.
  final int? number;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedContainer(
      duration: context.motion(Motion.transition),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: switch (mark) {
          DayMark.stamped => colors.accent,
          DayMark.excused => colors.yolkSoft,
          DayMark.none => colors.muted,
        },
        border: isToday ? Border.all(color: colors.text, width: 2) : null,
      ),
      child: switch (mark) {
        DayMark.stamped => Hanamaru(size: size * 0.8, color: AppColors.onWarm),
        DayMark.excused => Icon(
          Icons.sticky_note_2_rounded,
          size: size * 0.55,
          color: colors.text,
        ),
        DayMark.none => switch (number) {
          null => null,
          final number => FittedBox(
            child: Text(
              '$number',
              style: context.text.bodyMedium?.copyWith(color: colors.textMuted),
            ),
          ),
        },
      },
    );
  }
}
