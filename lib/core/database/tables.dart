import 'package:drift/drift.dart';

// Content tables: replaced whenever a newer curriculum ships with the app.

@DataClassName('CourseRow')
class Courses extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('UnitRow')
class Units extends Table {
  TextColumn get id => text()();
  TextColumn get courseId => text().references(Courses, #id)();
  IntColumn get position => integer()();
  TextColumn get stage => text()();

  /// Names the picture for lessons that have no character to show.
  TextColumn get icon => text().nullable()();
  TextColumn get title => text()();
  TextColumn get subtitle => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('LessonRow')
class Lessons extends Table {
  TextColumn get id => text()();
  TextColumn get unitId => text().references(Units, #id)();
  IntColumn get position => integer()();
  TextColumn get title => text()();
  TextColumn get subtitle => text()();
  IntColumn get xpReward => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('KanaRow')
class KanaCharacters extends Table {
  TextColumn get character => text()();
  TextColumn get script => text()();
  TextColumn get romaji => text()();
  TextColumn get lessonId => text().references(Lessons, #id)();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {character};
}

@DataClassName('WordRow')
class Vocabulary extends Table {
  TextColumn get id => text()();
  TextColumn get japanese => text()();

  /// Kana only, with spaces between words.
  TextColumn get reading => text()();
  TextColumn get romaji => text()();
  TextColumn get english => text()();
  TextColumn get exampleJapanese => text().nullable()();
  TextColumn get exampleReading => text().nullable()();
  TextColumn get exampleRomaji => text().nullable()();
  TextColumn get exampleEnglish => text().nullable()();
  TextColumn get lessonId => text().references(Lessons, #id)();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// What a lesson about small っ or long ー explains.
@DataClassName('SoundPointRow')
class SoundPoints extends Table {
  TextColumn get lessonId => text().references(Lessons, #id)();
  TextColumn get symbol => text()();
  TextColumn get pattern => text()();
  TextColumn get meaning => text()();
  TextColumn get explanation => text()();

  @override
  Set<Column> get primaryKey => {lessonId};
}

@DataClassName('SoundWordRow')
class SoundWords extends Table {
  TextColumn get id => text()();
  TextColumn get japanese => text()();
  TextColumn get romaji => text()();
  TextColumn get english => text()();

  /// Wrong spellings with their romaji: "きて=kite,きつて=kitsute".
  TextColumn get wrong => text()();
  TextColumn get lessonId => text().references(Lessons, #id)();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('GrammarPointRow')
class GrammarPoints extends Table {
  TextColumn get lessonId => text().references(Lessons, #id)();
  TextColumn get symbol => text()();
  TextColumn get pattern => text()();
  TextColumn get meaning => text()();
  TextColumn get explanation => text()();

  @override
  Set<Column> get primaryKey => {lessonId};
}

@DataClassName('GrammarSentenceRow')
class GrammarSentences extends Table {
  TextColumn get id => text()();
  TextColumn get japanese => text()();
  TextColumn get reading => text()();
  TextColumn get romaji => text()();
  TextColumn get english => text()();
  IntColumn get gap => integer()();

  /// Wrong choices for the gap, separated by commas.
  TextColumn get wrong => text()();
  TextColumn get lessonId => text().references(Lessons, #id)();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('GrammarChangeRow')
class GrammarChanges extends Table {
  TextColumn get lessonId => text().references(Lessons, #id)();
  IntColumn get position => integer()();
  TextColumn get fromForm => text()();
  TextColumn get toForm => text()();
  TextColumn get romaji => text()();
  TextColumn get english => text()();

  /// Other right answers, separated by commas.
  TextColumn get also => text()();

  @override
  Set<Column> get primaryKey => {lessonId, position};
}

@DataClassName('KanjiRow')
class KanjiCharacters extends Table {
  TextColumn get character => text()();
  TextColumn get meaning => text()();

  /// Readings, separated by commas.
  TextColumn get onReadings => text()();
  TextColumn get kunReadings => text()();
  TextColumn get level => text()();
  TextColumn get lessonId => text().references(Lessons, #id)();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {character};
}

@DataClassName('KanjiWordRow')
class KanjiWords extends Table {
  TextColumn get character => text().references(KanjiCharacters, #character)();
  IntColumn get position => integer()();
  TextColumn get japanese => text()();
  TextColumn get reading => text()();
  TextColumn get romaji => text()();
  TextColumn get english => text()();

  @override
  Set<Column> get primaryKey => {character, position};
}

@DataClassName('DialogueRow')
class Dialogues extends Table {
  TextColumn get lessonId => text().references(Lessons, #id)();
  TextColumn get partner => text()();
  TextColumn get scene => text()();

  @override
  Set<Column> get primaryKey => {lessonId};
}

@DataClassName('DialogueLineRow')
class DialogueLines extends Table {
  TextColumn get id => text()();
  BoolColumn get isLearner => boolean()();
  TextColumn get japanese => text()();
  TextColumn get reading => text()();
  TextColumn get romaji => text()();
  TextColumn get english => text()();
  IntColumn get gap => integer()();

  /// Wrong choices for the gap, separated by commas, some with "=meaning".
  TextColumn get wrong => text()();
  TextColumn get lessonId => text().references(Lessons, #id)();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

// Learner tables: never overwritten by a content update. Lesson ids are
// deliberately not foreign keys, so progress survives a curriculum change.

@DataClassName('UserRow')
class Users extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}

@DataClassName('LessonProgressRow')
class LessonProgress extends Table {
  TextColumn get lessonId => text()();
  TextColumn get firstCompletedOn => text()();
  RealColumn get bestAccuracy => real()();
  IntColumn get completions => integer()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {lessonId};
}

/// Append-only. Totals are always summed from here, never stored, so two
/// devices can later be merged without losing or double-counting XP.
@DataClassName('XpRow')
class XpTransactions extends Table {
  TextColumn get id => text()();
  IntColumn get amount => integer()();
  TextColumn get source => text()();
  TextColumn get earnedOn => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('StreakDayRow')
class StreakDays extends Table {
  TextColumn get day => text()();

  /// A missed day covered by an absence note, rather than a day with a lesson.
  BoolColumn get excused => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {day};
}

/// One row per quest already paid out, so none is ever paid twice.
@DataClassName('QuestRewardRow')
class QuestRewards extends Table {
  TextColumn get day => text()();
  TextColumn get quest => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {day, quest};
}

/// When to ask about each learned character or word again. Ids look like
/// "kana:あ", "word:dog" and "sound:kitte", so they survive a curriculum change.
@DataClassName('ReviewRow')
class ReviewSchedules extends Table {
  TextColumn get itemId => text()();
  IntColumn get step => integer()();
  TextColumn get dueOn => text()();
  IntColumn get mistakes => integer()();
  BoolColumn get isMissed => boolean()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {itemId};
}

@DataClassName('AchievementUnlockRow')
class AchievementUnlocks extends Table {
  TextColumn get id => text()();
  TextColumn get unlockedOn => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
