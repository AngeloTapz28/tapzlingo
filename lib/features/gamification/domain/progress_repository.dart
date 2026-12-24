import '../../../core/utils/local_date.dart';
import '../../learn/domain/course.dart';
import 'achievement.dart';
import 'attendance.dart';
import 'lesson_reward.dart';
import 'today_activity.dart';

abstract interface class ProgressRepository {
  Stream<int> watchTotalXp();

  /// XP earned from [first] to [last], both included.
  Stream<int> watchXpBetween(LocalDate first, LocalDate last);

  /// XP per day from [first] to [last]. Days without any are left out.
  Stream<Map<LocalDate, int>> watchDailyXp(LocalDate first, LocalDate last);
  Stream<TodayActivity> watchActivity(LocalDate day);
  Stream<List<LearnedItem>> watchRecentItems({int limit = 10});

  /// Saves progress, XP, the streak day, finished quests and achievements
  /// together, or none of them. [xp] is what the lesson is worth the first
  /// time; the reward says what was really earned. [results] says which
  /// characters and words were right, by review id.
  Future<LessonReward> recordLessonCompletion({
    required String lessonId,
    required int xp,
    required double accuracy,
    Map<String, bool> results = const {},
  });

  /// Saves a finished practice session, which also counts for the streak.
  Future<LessonReward> recordPractice({
    required int xp,
    required Map<String, bool> results,
  });
}

abstract interface class AttendanceRepository {
  Stream<Attendance> watch();

  /// Uses absence notes for days missed since the last lesson, if there are
  /// enough of them to save the streak.
  Future<void> excuseMissedDays(LocalDate today);
}

abstract interface class AchievementRepository {
  Stream<LearnerStats> watchStats();

  /// Unlocked achievements and the day each was earned.
  Stream<Map<Achievement, LocalDate>> watchUnlocked();

  /// Unlocks everything newly earned and returns it.
  Future<List<Achievement>> unlockEarned();
}
