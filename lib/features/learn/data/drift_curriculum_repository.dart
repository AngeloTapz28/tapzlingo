import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/local_date.dart';
import '../domain/course.dart';
import '../domain/curriculum_repository.dart';

typedef _Json = Map<String, dynamic>;

class DriftCurriculumRepository implements CurriculumRepository {
  DriftCurriculumRepository(this._db, this._bundle, this._clock);

  static const _curriculumAsset = 'assets/content/curriculum.json';
  static const _vocabularyAsset = 'assets/content/vocabulary.json';
  static const _grammarAsset = 'assets/content/grammar.json';
  static const _kanjiAsset = 'assets/content/kanji.json';
  static const _dialogueAsset = 'assets/content/dialogues.json';
  static const _soundAsset = 'assets/content/sounds.json';
  static const _versionKey = 'content_version';

  final AppDatabase _db;
  final AssetBundle _bundle;
  final Clock _clock;

  @override
  Future<void> syncBundledContent() async {
    final json = await _load(_curriculumAsset);
    final version = json['version'] as int;
    final stored = await (_db.select(
      _db.settings,
    )..where((row) => row.key.equals(_versionKey))).getSingleOrNull();
    if (stored != null && int.parse(stored.value) >= version) return;

    final vocabulary = await _load(_vocabularyAsset);
    final words = {
      for (final word in _maps(vocabulary['words'])) word['id'] as String: word,
    };

    final grammar =
        (await _load(_grammarAsset))['lessons'] as _Json? ?? const {};

    final kanji = (await _load(_kanjiAsset))['lessons'] as _Json? ?? const {};

    final dialogues =
        (await _load(_dialogueAsset))['lessons'] as _Json? ?? const {};

    final sounds = (await _load(_soundAsset))['lessons'] as _Json? ?? const {};

    // All or nothing: a faulty file leaves the previous lessons in place.
    await _db.transaction(() async {
      // Children first, to satisfy the foreign keys.
      await _db.delete(_db.dialogueLines).go();
      await _db.delete(_db.dialogues).go();
      await _db.delete(_db.kanjiWords).go();
      await _db.delete(_db.kanjiCharacters).go();
      await _db.delete(_db.grammarChanges).go();
      await _db.delete(_db.grammarSentences).go();
      await _db.delete(_db.grammarPoints).go();
      await _db.delete(_db.soundWords).go();
      await _db.delete(_db.soundPoints).go();
      await _db.delete(_db.vocabulary).go();
      await _db.delete(_db.kanaCharacters).go();
      await _db.delete(_db.lessons).go();
      await _db.delete(_db.units).go();
      await _db.delete(_db.courses).go();
      await _db.batch(
        (batch) =>
            _import(batch, json, words, grammar, kanji, dialogues, sounds),
      );
      await _db
          .into(_db.settings)
          .insertOnConflictUpdate(
            SettingsCompanion.insert(
              key: _versionKey,
              value: '$version',
              updatedAt: _clock(),
            ),
          );
    });
  }

  Future<_Json> _load(String asset) async =>
      jsonDecode(await _bundle.loadString(asset)) as _Json;

  void _import(
    Batch batch,
    _Json json,
    Map<String, _Json> words,
    _Json grammar,
    _Json kanji,
    _Json dialogues,
    _Json sounds,
  ) {
    final course = json['course'] as _Json;
    final courseId = course['id'] as String;
    batch.insert(
      _db.courses,
      CoursesCompanion.insert(id: courseId, title: course['title'] as String),
    );
    for (final (unitIndex, unit) in _maps(json['units']).indexed) {
      final unitId = unit['id'] as String;
      batch.insert(
        _db.units,
        UnitsCompanion.insert(
          id: unitId,
          courseId: courseId,
          position: unitIndex,
          // Throws on an unknown stage, which cancels the import.
          stage: Stage.values.byName(unit['stage'] as String).name,
          icon: Value(unit['icon'] as String?),
          title: unit['title'] as String,
          subtitle: unit['subtitle'] as String,
        ),
      );
      for (final (lessonIndex, lesson) in _maps(unit['lessons']).indexed) {
        _importLesson(batch, unit, lessonIndex, lesson, words);
        if (lesson['grammar'] == true) {
          final id = lesson['id'] as String;
          final point = grammar[id] as _Json?;
          if (point == null) throw FormatException('No grammar for "$id".');
          _importGrammar(batch, id, point);
        }
        if (lesson['dialogue'] == true) {
          final id = lesson['id'] as String;
          final dialogue = dialogues[id] as _Json?;
          if (dialogue == null) throw FormatException('No dialogue for "$id".');
          _importDialogue(batch, id, dialogue);
        }
        if (lesson['sound'] == true) {
          final id = lesson['id'] as String;
          final sound = sounds[id] as _Json?;
          if (sound == null) throw FormatException('No sound for "$id".');
          _importSound(batch, id, sound);
        }
        if (lesson['kanji'] == true) {
          final id = lesson['id'] as String;
          final entries = kanji[id];
          if (entries == null) throw FormatException('No kanji for "$id".');
          _importKanji(batch, id, _maps(entries));
        }
      }
    }
  }

  void _importLesson(
    Batch batch,
    _Json unit,
    int index,
    _Json lesson,
    Map<String, _Json> words,
  ) {
    final lessonId = lesson['id'] as String;
    final kana = (lesson['kana'] as List? ?? const []).cast<List<dynamic>>();
    final wordIds = (lesson['words'] as List? ?? const []).cast<String>();
    final kinds = [
      kana.isNotEmpty,
      wordIds.isNotEmpty,
      lesson['grammar'] == true,
      lesson['kanji'] == true,
      lesson['dialogue'] == true,
      lesson['sound'] == true,
    ];
    if (kinds.where((isPresent) => isPresent).length != 1) {
      throw FormatException('$lessonId must teach exactly one kind of thing.');
    }
    batch.insert(
      _db.lessons,
      LessonsCompanion.insert(
        id: lessonId,
        unitId: unit['id'] as String,
        position: index,
        title: lesson['title'] as String,
        subtitle: lesson['subtitle'] as String,
        xpReward: lesson['xp'] as int,
      ),
    );
    for (final (position, entry) in kana.indexed) {
      batch.insert(
        _db.kanaCharacters,
        KanaCharactersCompanion.insert(
          character: entry[0] as String,
          romaji: entry[1] as String,
          script: unit['stage'] as String,
          lessonId: lessonId,
          position: position,
        ),
      );
    }
    for (final (position, id) in wordIds.indexed) {
      final word = words[id];
      if (word == null) throw FormatException('$lessonId: no word "$id".');
      final example = word['example'] as _Json?;
      batch.insert(
        _db.vocabulary,
        VocabularyCompanion.insert(
          id: id,
          japanese: word['japanese'] as String,
          reading: word['reading'] as String,
          romaji: word['romaji'] as String,
          english: word['english'] as String,
          exampleJapanese: Value(example?['japanese'] as String?),
          exampleReading: Value(example?['reading'] as String?),
          exampleRomaji: Value(example?['romaji'] as String?),
          exampleEnglish: Value(example?['english'] as String?),
          lessonId: lessonId,
          position: position,
        ),
      );
    }
  }

  void _importGrammar(Batch batch, String lessonId, _Json point) {
    batch.insert(
      _db.grammarPoints,
      GrammarPointsCompanion.insert(
        lessonId: lessonId,
        symbol: point['symbol'] as String,
        pattern: point['pattern'] as String,
        meaning: point['meaning'] as String,
        explanation: point['explanation'] as String,
      ),
    );
    for (final (position, entry) in _maps(point['sentences']).indexed) {
      batch.insert(
        _db.grammarSentences,
        GrammarSentencesCompanion.insert(
          id: entry['id'] as String,
          japanese: entry['japanese'] as String,
          reading: entry['reading'] as String,
          romaji: entry['romaji'] as String,
          english: entry['english'] as String,
          gap: entry['gap'] as int,
          wrong: (entry['wrong'] as List).join(','),
          lessonId: lessonId,
          position: position,
        ),
      );
    }
    for (final (position, entry) in _maps(point['changes']).indexed) {
      batch.insert(
        _db.grammarChanges,
        GrammarChangesCompanion.insert(
          lessonId: lessonId,
          position: position,
          fromForm: entry['from'] as String,
          toForm: entry['to'] as String,
          romaji: entry['romaji'] as String,
          english: entry['english'] as String,
          also: (entry['also'] as List? ?? const []).join(','),
        ),
      );
    }
  }

  void _importSound(Batch batch, String lessonId, _Json sound) {
    batch.insert(
      _db.soundPoints,
      SoundPointsCompanion.insert(
        lessonId: lessonId,
        symbol: sound['symbol'] as String,
        pattern: sound['pattern'] as String,
        meaning: sound['meaning'] as String,
        explanation: sound['explanation'] as String,
      ),
    );
    for (final (position, word) in _maps(sound['words']).indexed) {
      final wrong = word['wrong'] as _Json;
      batch.insert(
        _db.soundWords,
        SoundWordsCompanion.insert(
          id: word['id'] as String,
          japanese: word['japanese'] as String,
          romaji: word['romaji'] as String,
          english: word['english'] as String,
          wrong: [
            for (final MapEntry(:key, :value) in wrong.entries) '$key=$value',
          ].join(','),
          lessonId: lessonId,
          position: position,
        ),
      );
    }
  }

  Future<Map<String, SoundPoint>> _loadSounds() async {
    final points = await _db.select(_db.soundPoints).get();
    final words = await (_db.select(
      _db.soundWords,
    )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();
    return {
      for (final point in points)
        point.lessonId: SoundPoint(
          symbol: point.symbol,
          pattern: point.pattern,
          meaning: point.meaning,
          explanation: point.explanation,
          words: [
            for (final row in words)
              if (row.lessonId == point.lessonId)
                SoundWord(
                  id: row.id,
                  spelling: Spelling(row.japanese, row.romaji),
                  english: row.english,
                  wrong: [
                    for (final entry in row.wrong.split(','))
                      Spelling(entry.split('=').first, entry.split('=').last),
                  ],
                ),
          ],
        ),
    };
  }

  void _importDialogue(Batch batch, String lessonId, _Json dialogue) {
    batch.insert(
      _db.dialogues,
      DialoguesCompanion.insert(
        lessonId: lessonId,
        partner: dialogue['partner'] as String,
        scene: dialogue['scene'] as String,
      ),
    );
    for (final (position, line) in _maps(dialogue['lines']).indexed) {
      batch.insert(
        _db.dialogueLines,
        DialogueLinesCompanion.insert(
          id: line['id'] as String,
          isLearner: line['isLearner'] as bool,
          japanese: line['japanese'] as String,
          reading: line['reading'] as String,
          romaji: line['romaji'] as String,
          english: line['english'] as String,
          gap: line['gap'] as int,
          wrong: (line['wrong'] as List).join(','),
          lessonId: lessonId,
          position: position,
        ),
      );
    }
  }

  Future<Map<String, Dialogue>> _loadDialogues() async {
    final dialogues = await _db.select(_db.dialogues).get();
    final lines = await (_db.select(
      _db.dialogueLines,
    )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();
    return {
      for (final dialogue in dialogues)
        dialogue.lessonId: Dialogue(
          partner: dialogue.partner,
          scene: dialogue.scene,
          lines: [
            for (final row in lines)
              if (row.lessonId == dialogue.lessonId)
                DialogueLine(
                  isLearner: row.isLearner,
                  sentence: GrammarSentence.stored(
                    id: row.id,
                    text: Example(
                      japanese: row.japanese,
                      reading: row.reading,
                      romaji: row.romaji,
                      english: row.english,
                    ),
                    gap: row.gap,
                    wrong: row.wrong,
                    topic: 'talk',
                  ),
                ),
          ],
        ),
    };
  }

  void _importKanji(Batch batch, String lessonId, List<_Json> entries) {
    for (final (position, entry) in entries.indexed) {
      final character = entry['character'] as String;
      batch.insert(
        _db.kanjiCharacters,
        KanjiCharactersCompanion.insert(
          character: character,
          meaning: entry['meaning'] as String,
          onReadings: (entry['on'] as List).join(','),
          kunReadings: (entry['kun'] as List).join(','),
          level: entry['level'] as String,
          lessonId: lessonId,
          position: position,
        ),
      );
      for (final (index, word) in _maps(entry['words']).indexed) {
        batch.insert(
          _db.kanjiWords,
          KanjiWordsCompanion.insert(
            character: character,
            position: index,
            japanese: word['japanese'] as String,
            reading: word['reading'] as String,
            romaji: word['romaji'] as String,
            english: word['english'] as String,
          ),
        );
      }
    }
  }

  Future<Map<String, List<Kanji>>> _loadKanji() async {
    final characters = await (_db.select(
      _db.kanjiCharacters,
    )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();
    final words = await (_db.select(
      _db.kanjiWords,
    )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();
    List<String> list(String text) => text.isEmpty ? const [] : text.split(',');
    final lessons = <String, List<Kanji>>{};
    for (final row in characters) {
      lessons
          .putIfAbsent(row.lessonId, () => [])
          .add(
            Kanji(
              character: row.character,
              meaning: row.meaning,
              on: list(row.onReadings),
              kun: list(row.kunReadings),
              level: row.level,
              words: [
                for (final word in words)
                  if (word.character == row.character)
                    KanjiWord(
                      japanese: word.japanese,
                      reading: word.reading,
                      romaji: word.romaji,
                      english: word.english,
                    ),
              ],
            ),
          );
    }
    return lessons;
  }

  /// Loaded by itself: joined to the lessons it would multiply their rows.
  Future<Map<String, GrammarPoint>> _loadGrammar() async {
    final points = await _db.select(_db.grammarPoints).get();
    final sentences = await (_db.select(
      _db.grammarSentences,
    )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();
    final changes = await (_db.select(
      _db.grammarChanges,
    )..orderBy([(row) => OrderingTerm.asc(row.position)])).get();
    return {
      for (final point in points)
        point.lessonId: GrammarPoint(
          symbol: point.symbol,
          pattern: point.pattern,
          meaning: point.meaning,
          explanation: point.explanation,
          sentences: [
            for (final row in sentences)
              if (row.lessonId == point.lessonId)
                GrammarSentence.stored(
                  id: row.id,
                  text: Example(
                    japanese: row.japanese,
                    reading: row.reading,
                    romaji: row.romaji,
                    english: row.english,
                  ),
                  gap: row.gap,
                  wrong: row.wrong,
                  topic: 'grammar',
                ),
          ],
          changes: [
            for (final row in changes)
              if (row.lessonId == point.lessonId)
                GrammarChange(
                  from: row.fromForm,
                  to: row.toForm,
                  romaji: row.romaji,
                  english: row.english,
                  also: row.also.isEmpty ? const [] : row.also.split(','),
                ),
          ],
        ),
    };
  }

  static List<_Json> _maps(dynamic value) => (value as List).cast<_Json>();

  @override
  Stream<Course> watchCourse() {
    final query =
        _db.select(_db.units).join([
          innerJoin(_db.courses, _db.courses.id.equalsExp(_db.units.courseId)),
          innerJoin(_db.lessons, _db.lessons.unitId.equalsExp(_db.units.id)),
          // A lesson has characters or words, never both, so these two joins
          // cannot multiply each other's rows.
          leftOuterJoin(
            _db.kanaCharacters,
            _db.kanaCharacters.lessonId.equalsExp(_db.lessons.id),
          ),
          leftOuterJoin(
            _db.vocabulary,
            _db.vocabulary.lessonId.equalsExp(_db.lessons.id),
          ),
          leftOuterJoin(
            _db.lessonProgress,
            _db.lessonProgress.lessonId.equalsExp(_db.lessons.id),
          ),
        ])..orderBy([
          OrderingTerm.asc(_db.units.position),
          OrderingTerm.asc(_db.lessons.position),
          OrderingTerm.asc(_db.kanaCharacters.position),
          OrderingTerm.asc(_db.vocabulary.position),
        ]);
    return query.watch().asyncMap(
      (rows) async => _toCourse(
        rows,
        await _loadGrammar(),
        await _loadKanji(),
        await _loadDialogues(),
        await _loadSounds(),
      ),
    );
  }

  /// Folds the joined rows (one per character or word) back into lessons.
  Course _toCourse(
    List<TypedResult> rows,
    Map<String, GrammarPoint> grammar,
    Map<String, List<Kanji>> kanji,
    Map<String, Dialogue> dialogues,
    Map<String, SoundPoint> sounds,
  ) {
    if (rows.isEmpty) throw StateError('The curriculum is empty.');
    final units = <String, UnitRow>{};
    final lessonsByUnit = <String, List<Lesson>>{};
    final lessons = <String, Lesson>{};
    for (final row in rows) {
      final unit = row.readTable(_db.units);
      final lessonRow = row.readTable(_db.lessons);
      units[unit.id] = unit;
      final lesson = lessons.putIfAbsent(lessonRow.id, () {
        final progress = row.readTableOrNull(_db.lessonProgress);
        final created = Lesson(
          id: lessonRow.id,
          number: lessons.length + 1,
          title: lessonRow.title,
          subtitle: lessonRow.subtitle,
          xpReward: lessonRow.xpReward,
          isComplete: progress != null,
          finishedOn: progress == null
              ? null
              : LocalDate.parse(progress.firstCompletedOn),
          icon: unit.icon,
          kana: [],
          words: [],
          grammar: grammar[lessonRow.id],
          kanji: kanji[lessonRow.id] ?? const [],
          dialogue: dialogues[lessonRow.id],
          sound: sounds[lessonRow.id],
        );
        lessonsByUnit.putIfAbsent(unit.id, () => []).add(created);
        return created;
      });
      final kana = row.readTableOrNull(_db.kanaCharacters);
      if (kana != null) lesson.kana.add(Kana(kana.character, kana.romaji));
      final word = row.readTableOrNull(_db.vocabulary);
      if (word != null) lesson.words.add(_toWord(word));
    }
    return Course(
      title: rows.first.readTable(_db.courses).title,
      units: [
        for (final unit in units.values)
          CourseUnit(
            id: unit.id,
            number: unit.position + 1,
            stage: Stage.values.byName(unit.stage),
            title: unit.title,
            subtitle: unit.subtitle,
            lessons: lessonsByUnit[unit.id]!,
          ),
      ],
    );
  }

  static Word _toWord(WordRow row) => Word(
    id: row.id,
    japanese: row.japanese,
    reading: row.reading,
    romaji: row.romaji,
    english: row.english,
    example: row.exampleJapanese == null
        ? null
        : Example(
            japanese: row.exampleJapanese!,
            reading: row.exampleReading!,
            romaji: row.exampleRomaji!,
            english: row.exampleEnglish!,
          ),
  );
}

final curriculumRepositoryProvider = Provider<CurriculumRepository>(
  (ref) => DriftCurriculumRepository(
    ref.watch(databaseProvider),
    rootBundle,
    ref.watch(clockProvider),
  ),
);

final courseProvider = StreamProvider<Course>(
  (ref) => ref.watch(curriculumRepositoryProvider).watchCourse(),
);
