import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../audio/data/audio_providers.dart';
import '../../audio/domain/speech_player.dart';
import '../../gamification/data/drift_progress_repository.dart';
import '../../gamification/domain/lesson_reward.dart';
import '../../learn/data/drift_curriculum_repository.dart';
import '../../practice/data/drift_review_repository.dart';
import '../../practice/domain/practice_book.dart';
import '../../practice/domain/practice_builder.dart';
import '../../profile/data/drift_learner_repository.dart';
import '../../writing/data/stroke_repository.dart';
import '../domain/exercise.dart';
import '../domain/lesson_builder.dart';
import '../domain/lesson_session.dart';

/// Overridden in tests to make lessons repeatable.
final randomProvider = Provider<Random>((ref) => Random());

/// What to play: a lesson by its id, or a kind of practice.
sealed class PlayRequest {
  const PlayRequest();
}

class PlayLesson extends PlayRequest {
  const PlayLesson(this.id);

  final String id;

  @override
  bool operator ==(Object other) => other is PlayLesson && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class PlayPractice extends PlayRequest {
  const PlayPractice(this.mode);

  final PracticeMode mode;

  @override
  bool operator ==(Object other) => other is PlayPractice && other.mode == mode;

  @override
  int get hashCode => mode.hashCode;
}

enum SaveStatus { none, saving, saved, failed }

class PlayerState {
  const PlayerState({
    required this.title,
    required this.session,
    this.save = SaveStatus.none,
    this.reward,
  });

  final String title;
  final LessonSession session;
  final SaveStatus save;

  /// What was earned, once saved.
  final LessonReward? reward;
}

/// Null when there is nothing to play: an unknown lesson, or no items.
final lessonPlayerProvider = AsyncNotifierProvider.autoDispose
    .family<LessonPlayer, PlayerState?, PlayRequest>(LessonPlayer.new);

class LessonPlayer extends AsyncNotifier<PlayerState?> {
  LessonPlayer(this.request);

  final PlayRequest request;

  /// What the lesson is worth the first time. Unused for practice.
  int _lessonXp = 0;

  // Everything is listened to, not watched: finishing changes the course and
  // the reviews, and that must not restart the session that caused it. Only
  // reading would wait forever when no other page has these loaded.
  @override
  Future<PlayerState?> build() async {
    ref
      ..listen(courseProvider, (_, _) {})
      ..listen(activeSpeechProvider, (_, _) {})
      ..listen(settingsProvider, (_, _) {})
      ..listen(strokeBookProvider, (_, _) {});
    if (request is PlayPractice) ref.listen(practiceBookProvider, (_, _) {});
    final course = await ref.read(courseProvider.future);
    final canSay = (await ref.read(activeSpeechProvider.future)).canSay;
    final settings = await ref.read(settingsProvider.future);
    final strokes = await ref.read(strokeBookProvider.future);
    final random = ref.read(randomProvider);
    switch (request) {
      case PlayLesson(:final id):
        final lesson = course.lessonById(id);
        if (lesson == null) return null;
        _lessonXp = lesson.xpReward;
        final steps = LessonBuilder(
          course: course,
          lesson: lesson,
          random: random,
          canSay: canSay,
          showRomaji: settings.romaji,
          strokesOf: (character) => strokes[character],
        ).build();
        return PlayerState(
          title: lesson.title,
          session: LessonSession.start(steps, hearts: settings.hearts),
        );
      case PlayPractice(:final mode):
        final book = await ref.read(practiceBookProvider.future);
        final entries = book.pick(
          mode,
          ref.read(todayProvider),
          random,
          canSay: canSay,
          canWrite: strokes.containsKey,
        );
        if (entries.isEmpty) return null;
        final steps = PracticeBuilder(
          course: course,
          random: random,
          canSay: canSay,
          showRomaji: settings.romaji,
          strokesOf: (character) => strokes[character],
        ).build(mode, entries);
        return PlayerState(
          title: mode.title,
          // Practice is for making mistakes, so it never uses hearts.
          session: LessonSession.start(steps, hearts: false),
        );
    }
  }

  LessonSession? get _session => state.value?.session;

  void submit(Grade grade) {
    if (_session?.phase != SessionPhase.asking) return;
    // Flashcards are not judged by the app, so it makes no sound.
    if (_session!.current is! Flashcard) {
      _play(grade.isCorrect ? SoundEffect.correct : SoundEffect.wrong);
    }
    _update(_session!.answer(grade));
  }

  void next() {
    final session = _session;
    if (session == null) return;
    final canMove = switch (session.phase) {
      SessionPhase.feedback => true,
      SessionPhase.asking => session.current is! Exercise,
      _ => false,
    };
    if (canMove) _update(session.next());
  }

  void continueWithoutHearts() {
    if (_session?.phase != SessionPhase.outOfHearts) return;
    _update(_session!.continueWithoutHearts());
  }

  /// Leaves out all questions of one kind for the rest of the session.
  void skip(ExerciseKind kind) {
    if (_session?.phase != SessionPhase.asking) return;
    _update(_session!.without(kind));
  }

  void _update(LessonSession session) {
    state = AsyncData(PlayerState(title: state.value!.title, session: session));
    if (session.phase == SessionPhase.finished) {
      _play(SoundEffect.finish);
      save();
    }
  }

  void _play(SoundEffect effect) {
    if (ref.read(settingsProvider).value?.soundEffects ?? false) {
      ref.read(soundEffectsProvider).play(effect);
    }
  }

  /// Runs once by itself at the end, and again only from the "Try again"
  /// button after a failure.
  Future<void> save() async {
    final current = state.value!;
    if (current.save case SaveStatus.saving || SaveStatus.saved) return;
    _setSave(SaveStatus.saving);
    final progress = ref.read(progressRepositoryProvider);
    final results = current.session.results;
    try {
      final reward = await switch (request) {
        PlayLesson(:final id) => progress.recordLessonCompletion(
          lessonId: id,
          xp: _lessonXp,
          accuracy: current.session.accuracy,
          results: results,
        ),
        PlayPractice() => progress.recordPractice(
          xp: PracticeBook.xpFor(results),
          results: results,
        ),
      };
      _setSave(SaveStatus.saved, reward);
    } on Object {
      _setSave(SaveStatus.failed);
    }
  }

  /// Keeps the answers of a practice session that is left early. Returns
  /// false if they could not be saved. A lesson only counts when finished.
  Future<bool> saveUnfinished() async {
    final results = _session?.results ?? const {};
    if (request is! PlayPractice || results.isEmpty) return true;
    try {
      await ref.read(reviewRepositoryProvider).record(results);
      return true;
    } on Object {
      return false;
    }
  }

  void _setSave(SaveStatus status, [LessonReward? reward]) {
    if (!ref.mounted) return;
    final current = state.value!;
    state = AsyncData(
      PlayerState(
        title: current.title,
        session: current.session,
        save: status,
        reward: reward,
      ),
    );
  }
}
