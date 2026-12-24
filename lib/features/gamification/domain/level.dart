/// A learner's level, always derived from lifetime XP.
///
/// Level 1 needs 50 XP and every level after it needs 25 more than the last,
/// so early levels come quickly.
class Level {
  const Level._(this.number, this.xpIntoLevel, this.xpForLevel);

  factory Level.fromXp(int totalXp) {
    var remaining = totalXp < 0 ? 0 : totalXp;
    var number = 1;
    while (remaining >= _cost(number)) {
      remaining -= _cost(number);
      number++;
    }
    return Level._(number, remaining, _cost(number));
  }

  static int _cost(int level) => 50 + 25 * (level - 1);

  final int number;
  final int xpIntoLevel;
  final int xpForLevel;

  int get xpToNext => xpForLevel - xpIntoLevel;
  double get progress => xpIntoLevel / xpForLevel;
}
