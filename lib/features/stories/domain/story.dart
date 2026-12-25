import '../../../core/widgets/teacher.dart';
import '../../learn/domain/course.dart';
import '../../learn/presentation/places/place.dart';

/// The teacher, or anything there is a word picture of.
class StoryActor {
  const StoryActor({
    required this.who,
    required this.x,
    required this.size,
    this.mood = Mood.happy,
    this.prop,
  });

  factory StoryActor.fromJson(Map<String, dynamic> json) => StoryActor(
    who: json['who'] as String,
    x: (json['x'] as num).toDouble(),
    size: (json['size'] as num).toDouble(),
    mood: switch (json['mood']) {
      final String name => Mood.values.byName(name),
      _ => Mood.happy,
    },
    prop: switch (json['prop']) {
      final String name => Prop.values.byName(name),
      _ => null,
    },
  );

  static const teacher = 'teacher';

  /// "teacher", or the id of a word.
  final String who;

  /// The middle, from 0 at the left edge to 1 at the right one.
  final double x;
  final double size;
  final Mood mood;
  final Prop? prop;
}

class StoryPanel {
  const StoryPanel({
    required this.scenery,
    required this.actors,
    required this.speaker,
    required this.line,
    this.sound,
  });

  factory StoryPanel.fromJson(Map<String, dynamic> json) => StoryPanel(
    scenery: _scenery(json),
    actors: [
      for (final actor in json['actors'] as List)
        StoryActor.fromJson(actor as Map<String, dynamic>),
    ],
    speaker: json['speaker'] as int,
    line: Example(
      japanese: json['japanese'] as String,
      reading: json['reading'] as String,
      romaji: json['romaji'] as String,
      english: json['english'] as String,
    ),
    sound: json['sound'] as String?,
  );

  final Scenery scenery;
  final List<StoryActor> actors;

  /// Which of the [actors] says the [line].
  final int speaker;
  final Example line;

  /// Written across the picture, as in a manga.
  final String? sound;
}

class StoryQuestion {
  const StoryQuestion({
    required this.ask,
    required this.choices,
    required this.answer,
  });

  factory StoryQuestion.fromJson(Map<String, dynamic> json) => StoryQuestion(
    ask: json['ask'] as String,
    choices: [
      for (final choice
          in (json['choices'] as List).cast<Map<String, dynamic>>())
        (text: choice['text'] as String, picture: choice['picture'] as String?),
    ],
    answer: json['answer'] as int,
  );

  final String ask;
  final List<({String text, String? picture})> choices;
  final int answer;
}

/// A short comic made of words from the lessons.
class Story {
  const Story({
    required this.id,
    required this.title,
    required this.english,
    required this.unitId,
    required this.cover,
    required this.coverPicture,
    required this.panels,
    required this.questions,
  });

  factory Story.fromJson(Map<String, dynamic> json) {
    final cover = json['cover'] as Map<String, dynamic>;
    return Story(
      id: json['id'] as String,
      title: json['title'] as String,
      english: json['english'] as String,
      unitId: json['unit'] as String,
      cover: _scenery(cover),
      coverPicture: cover['who'] as String,
      panels: [
        for (final panel in json['panels'] as List)
          StoryPanel.fromJson(panel as Map<String, dynamic>),
      ],
      questions: [
        for (final question in json['questions'] as List)
          StoryQuestion.fromJson(question as Map<String, dynamic>),
      ],
    );
  }

  /// Saved with the learner's progress, so never change one.
  final String id;
  final String title;
  final String english;

  /// The unit that teaches most of its words.
  final String unitId;
  final Scenery cover;
  final String coverPicture;
  final List<StoryPanel> panels;
  final List<StoryQuestion> questions;

  static const xp = 10;

  /// Half for reading it again, as with lessons.
  static int xpFor({required bool isRepeat}) => isRepeat ? xp ~/ 2 : xp;
}

Scenery _scenery(Map<String, dynamic> json) => (
  place: Place.values.byName(json['place'] as String),
  isAutumn: json['autumn'] as bool? ?? false,
);
