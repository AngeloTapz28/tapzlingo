import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../domain/achievement.dart';

IconData achievementIcon(Achievement achievement) => switch (achievement) {
  Achievement.firstLesson => Icons.flag_rounded,
  Achievement.perfectLesson => Icons.star_rounded,
  Achievement.homeworkDone => Icons.assignment_turned_in_rounded,
  Achievement.sevenDayStreak => Icons.local_florist_rounded,
  Achievement.levelFive => Icons.trending_up_rounded,
  Achievement.hiraganaMaster => Icons.edit_rounded,
  Achievement.katakanaMaster => Icons.brush_rounded,
  Achievement.fullVoice => Icons.record_voice_over_rounded,
  Achievement.hundredWords => Icons.menu_book_rounded,
  Achievement.grammarBeginner => Icons.account_tree_rounded,
  Achievement.fiftyKanji => Icons.history_edu_rounded,
  Achievement.goodCompany => Icons.forum_rounded,
  Achievement.tenPerfect => Icons.workspace_premium_rounded,
  Achievement.thirtyDayStreak => Icons.calendar_month_rounded,
};

class AchievementBadge extends StatelessWidget {
  const AchievementBadge({
    required this.achievement,
    required this.isUnlocked,
    this.size = 56,
    super.key,
  });

  final Achievement achievement;
  final bool isUnlocked;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isUnlocked ? colors.yolk : colors.muted,
      ),
      child: Icon(
        achievementIcon(achievement),
        size: size * 0.5,
        color: isUnlocked ? AppColors.onWarm : colors.textMuted,
      ),
    );
  }
}
