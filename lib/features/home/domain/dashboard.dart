import '../../../core/utils/local_date.dart';
import '../../gamification/domain/attendance.dart';
import '../../gamification/domain/daily_quest.dart';
import '../../gamification/domain/level.dart';
import '../../gamification/domain/today_activity.dart';
import '../../learn/domain/course.dart';
import '../../profile/domain/learner.dart';

/// Everything the home screen shows, worked out from saved data.
class Dashboard {
  Dashboard({
    required this.profile,
    required this.goal,
    required this.course,
    required this.totalXp,
    required this.activity,
    required this.attendance,
    required this.recentItems,
    required this.today,
  });

  final LearnerProfile profile;
  final DailyGoal goal;
  final Course course;
  final int totalXp;
  final TodayActivity activity;
  final Attendance attendance;
  final List<LearnedItem> recentItems;
  final LocalDate today;

  late final level = Level.fromXp(totalXp);
  late final streak = attendance.streakOn(today);
  late final quests = DailyQuest.forDay(today, activity);

  double get goalProgress => (activity.xp / goal.xp).clamp(0, 1).toDouble();
  bool get goalReached => activity.xp >= goal.xp;
}
