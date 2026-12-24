/// Lifetime totals that achievements are judged by.
class LearnerStats {
  const LearnerStats({
    this.lessons = 0,
    this.perfectLessons = 0,
    this.hiragana = 0,
    this.katakana = 0,
    this.voiced = 0,
    this.words = 0,
    this.grammarLessons = 0,
    this.kanji = 0,
    this.conversations = 0,
    this.longestStreak = 0,
    this.fullHomeworkDays = 0,
    this.level = 1,
    this.practices = 0,
    this.averageScore,
  });

  final int lessons;
  final int perfectLessons;

  /// Basic characters only.
  final int hiragana;
  final int katakana;

  /// Voiced and combined characters, in both scripts.
  final int voiced;
  final int words;
  final int grammarLessons;
  final int kanji;
  final int conversations;
  final int longestStreak;

  /// Days on which every quest was finished.
  final int fullHomeworkDays;
  final int level;
  final int practices;

  /// The mean of each lesson's best score, from 0 to 1. Null before any.
  final double? averageScore;
}

/// Names are saved in the database, so never rename one.
enum Achievement {
  firstLesson('First lesson', 'Finish your first lesson', 1),
  perfectLesson('Perfect lesson', 'Finish a lesson without a mistake', 1),
  homeworkDone('Homework done', 'Finish all three quests in one day', 1),
  sevenDayStreak('Seven-day streak', 'Study seven days in a row', 7),
  levelFive('Level five', 'Reach level 5', 5),
  hiraganaMaster('Hiragana master', 'Learn all 46 basic hiragana', 46),
  katakanaMaster('Katakana master', 'Learn all 46 basic katakana', 46),
  fullVoice('Full voice', 'Learn all 116 voiced and combined sounds', 116),
  hundredWords('First 100 words', 'Learn 100 words', 100),
  grammarBeginner('Grammar beginner', 'Finish 4 grammar lessons', 4),
  fiftyKanji('First 50 kanji', 'Learn 50 kanji', 50),
  goodCompany('Good company', 'Finish 5 conversations', 5),
  tenPerfect('Top marks', 'Finish 10 different lessons without a mistake', 10),
  thirtyDayStreak('Thirty-day streak', 'Study thirty days in a row', 30);

  const Achievement(this.title, this.description, this.target);

  final String title;
  final String description;
  final int target;

  int valueIn(LearnerStats stats) => switch (this) {
    firstLesson => stats.lessons,
    perfectLesson || tenPerfect => stats.perfectLessons,
    homeworkDone => stats.fullHomeworkDays,
    sevenDayStreak || thirtyDayStreak => stats.longestStreak,
    levelFive => stats.level,
    hiraganaMaster => stats.hiragana,
    katakanaMaster => stats.katakana,
    fullVoice => stats.voiced,
    hundredWords => stats.words,
    grammarBeginner => stats.grammarLessons,
    fiftyKanji => stats.kanji,
    goodCompany => stats.conversations,
  };

  bool isEarnedBy(LearnerStats stats) => valueIn(stats) >= target;
}
