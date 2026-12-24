import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../../core/utils/local_date.dart';
import '../../gamification/data/drift_progress_repository.dart';
import '../../gamification/domain/progress_repository.dart';
import '../../profile/data/drift_learner_repository.dart';
import '../domain/leaderboard.dart';

/// Ranks the learner's real weekly XP among invented classmates. The screen
/// says they are samples.
class SampleLeaderboardRepository implements LeaderboardRepository {
  SampleLeaderboardRepository(this._progress, this._learnerName);

  /// Each classmate and the most XP they earn in a day.
  static const _classmates = {
    'Hana': 45,
    'Mateo': 40,
    'Yui': 35,
    'Priya': 30,
    'Kenji': 25,
    'Amara': 20,
    'Leo': 15,
    'Sofia': 10,
    'Noah': 5,
  };

  final ProgressRepository _progress;
  final String _learnerName;

  @override
  Stream<Leaderboard> watchWeek(LocalDate today) {
    final monday = today.startOfWeek;
    return _progress
        .watchXpBetween(monday, monday.addDays(6))
        .map(
          (xp) => Leaderboard([
            LeaderboardEntry(name: _learnerName, xp: xp, isLearner: true),
            for (final MapEntry(key: name, value: most) in _classmates.entries)
              LeaderboardEntry(name: name, xp: _weekXp(name, most, today)),
          ], isSample: true),
        );
  }

  /// The same date always gives the same score, and scores only ever rise
  /// during a week.
  static int _weekXp(String name, int most, LocalDate today) {
    var total = 0;
    for (var i = 0; i < today.weekday; i++) {
      final day = today.startOfWeek.addDays(i).dayNumber;
      final seed = name.codeUnits.fold(day, (h, c) => (h * 31 + c) % 1000003);
      total += seed % (most ~/ 5 + 1) * 5;
    }
    return total;
  }
}

final leaderboardRepositoryProvider = Provider<LeaderboardRepository>(
  (ref) => SampleLeaderboardRepository(
    ref.watch(progressRepositoryProvider),
    ref.watch(profileProvider).value?.name ?? 'You',
  ),
);

final leaderboardProvider = StreamProvider<Leaderboard>(
  (ref) => ref
      .watch(leaderboardRepositoryProvider)
      .watchWeek(ref.watch(todayProvider)),
);
