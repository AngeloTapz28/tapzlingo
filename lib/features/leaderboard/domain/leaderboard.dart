import '../../../core/utils/local_date.dart';

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.name,
    required this.xp,
    this.isLearner = false,
  });

  final String name;
  final int xp;
  final bool isLearner;
}

class Leaderboard {
  Leaderboard(List<LeaderboardEntry> entries, {required this.isSample})
    : entries = [...entries]..sort(_byRank);

  /// Highest XP first. The learner wins ties.
  static int _byRank(LeaderboardEntry a, LeaderboardEntry b) {
    if (a.xp != b.xp) return b.xp.compareTo(a.xp);
    if (a.isLearner != b.isLearner) return a.isLearner ? -1 : 1;
    return a.name.compareTo(b.name);
  }

  final List<LeaderboardEntry> entries;

  /// True when the other names are made up rather than real people.
  final bool isSample;

  int get learnerIndex => entries.indexWhere((entry) => entry.isLearner);
  int get rank => learnerIndex + 1;

  /// XP needed to pass the next person, or null in first place. Drawing level
  /// is enough, because the learner wins ties.
  int? get xpToNextRank => learnerIndex <= 0
      ? null
      : entries[learnerIndex - 1].xp - entries[learnerIndex].xp;
}

/// Weeks run from Monday to Sunday. An online version can replace the sample
/// one without changing any screen.
abstract interface class LeaderboardRepository {
  Stream<Leaderboard> watchWeek(LocalDate today);
}
