import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_theme.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/comic.dart';
import '../../../core/widgets/progress_bar.dart';
import '../../../core/widgets/status_views.dart';
import '../../../core/widgets/teacher.dart';
import '../../audio/data/audio_providers.dart';
import '../../audio/domain/speech_player.dart';
import '../../audio/presentation/tap_to_hear.dart';
import '../../gamification/data/drift_progress_repository.dart';
import '../../gamification/domain/lesson_reward.dart';
import '../../learn/presentation/places/backdrop.dart';
import '../../lesson/application/lesson_player.dart';
import '../../lesson/presentation/widgets/answer_tile.dart';
import '../../lesson/presentation/widgets/reward_list.dart';
import '../../profile/data/drift_learner_repository.dart';
import '../data/story_repository.dart';
import '../domain/story.dart';
import 'widgets/story_panel_view.dart';

/// Loads a story, then shows it.
class StoryPage extends ConsumerWidget {
  const StoryPage({required this.storyId, super.key});

  final String storyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stories = ref.watch(storiesProvider);
    // Watched here, so that both are ready when the story ends.
    final read = ref.watch(readStoriesProvider);
    ref.watch(settingsProvider);
    if (stories.hasError) {
      return Scaffold(
        body: MessageView(
          title: 'This story could not be loaded',
          message: 'Your progress is safe. Try loading it again.',
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(storiesProvider),
        ),
      );
    }
    if (!stories.hasValue || read.isLoading) {
      return const Scaffold(body: PageSkeleton());
    }
    final story = stories.requireValue
        .where((story) => story.id == storyId)
        .firstOrNull;
    if (story == null) {
      return Scaffold(
        body: MessageView(
          title: 'Story not found',
          message: 'This link does not lead to a story.',
          actionLabel: 'All stories',
          onAction: () => context.go('/learn/stories'),
        ),
      );
    }
    return _Reader(story: story);
  }
}

class _Reader extends ConsumerStatefulWidget {
  const _Reader({required this.story});

  final Story story;

  @override
  ConsumerState<_Reader> createState() => _ReaderState();
}

class _ReaderState extends ConsumerState<_Reader> {
  final _scroll = ScrollController();
  final _newest = GlobalKey();

  /// Kept here, as nothing can be looked up any more while closing.
  late final SpeechPlayer _speech;

  /// Panels on the page so far.
  int _shown = 1;
  bool _showEnglish = true;

  /// Null while reading, then the number of the question.
  int? _question;
  int? _chosen;
  bool _isFinished = false;
  SaveStatus _save = SaveStatus.none;
  LessonReward? _reward;

  Story get _story => widget.story;

  @override
  void initState() {
    super.initState();
    _speech = ref.read(speechPlayerProvider);
  }

  @override
  void dispose() {
    unawaited(_speech.stop());
    _scroll.dispose();
    super.dispose();
  }

  void _next() {
    if (_question == null) {
      if (_shown < _story.panels.length) {
        setState(() => _shown++);
        sayIfPossible(ref, _story.panels[_shown - 1].line.japanese);
        // Once it has been laid out.
        SchedulerBinding.instance.addPostFrameCallback((_) {
          final panel = _newest.currentContext;
          if (panel == null || !panel.mounted) return;
          final isTall =
              panel.size!.height > _scroll.position.viewportDimension;
          Scrollable.ensureVisible(
            panel,
            // The words are at the top, so that must never be cut off.
            alignment: isTall ? 0 : 0.5,
            duration: panel.motion(Motion.transition),
            curve: Motion.curve,
          );
        });
        return;
      }
      unawaited(_speech.stop());
      setState(() => _question = 0);
    } else if (_question! + 1 < _story.questions.length) {
      setState(() {
        _question = _question! + 1;
        _chosen = null;
      });
    } else {
      setState(() => _isFinished = true);
      _play(SoundEffect.finish);
      unawaited(_saveResult());
    }
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _answer(int index) {
    if (_chosen != null) return;
    setState(() => _chosen = index);
    _play(
      index == _story.questions[_question!].answer
          ? SoundEffect.correct
          : SoundEffect.wrong,
    );
  }

  Future<void> _saveResult() async {
    // Fetched now, because the learner may leave before it is all saved.
    final progress = ref.read(progressRepositoryProvider);
    final stories = ref.read(storyRepositoryProvider);
    final isRepeat =
        ref.read(readStoriesProvider).value?.contains(_story.id) ?? false;
    setState(() => _save = SaveStatus.saving);
    LessonReward? reward;
    var status = SaveStatus.saved;
    try {
      reward = await progress.recordPractice(
        xp: Story.xpFor(isRepeat: isRepeat),
        results: const {},
      );
      await stories.markRead(_story.id);
    } on Object {
      status = reward == null ? SaveStatus.failed : SaveStatus.saved;
    }
    if (!mounted) return;
    setState(() {
      _save = status;
      _reward = reward;
    });
  }

  void _play(SoundEffect effect) {
    if (ref.read(settingsProvider).value?.soundEffects ?? false) {
      ref.read(soundEffectsProvider).play(effect);
    }
  }

  void _leave() =>
      context.canPop() ? context.pop() : context.go('/learn/stories');

  double get _progress {
    final steps = _story.panels.length + _story.questions.length;
    if (_isFinished) return 1;
    return switch (_question) {
      null => _shown / steps,
      final question => (_story.panels.length + question) / steps,
    };
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Backdrop(
      scenery: _story.cover,
      child: SafeArea(
        child: Column(
          children: [
            _Header(
              progress: _progress,
              showEnglish: _showEnglish,
              onEnglish: _isFinished || _question != null
                  ? null
                  : () => setState(() => _showEnglish = !_showEnglish),
              onLeave: _leave,
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(
                  Space.lg,
                  Space.sm,
                  Space.lg,
                  Space.xl,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: _isFinished
                        ? _Finished(story: _story, save: _save, reward: _reward)
                        : _question == null
                        ? _panels(context)
                        : _ask(context, _question!),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.lg,
                Space.sm,
                Space.lg,
                Space.lg,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: SizedBox(width: double.infinity, child: _button()),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _button() {
    if (_isFinished) {
      return _save == SaveStatus.failed
          ? FilledButton(onPressed: _saveResult, child: const Text('Try again'))
          : FilledButton(
              onPressed: _save == SaveStatus.saved ? _leave : null,
              child: const Text('More stories'),
            );
    }
    if (_question != null) {
      return FilledButton(
        onPressed: _chosen == null ? null : _next,
        child: const Text('Continue'),
      );
    }
    return FilledButton(
      onPressed: _next,
      child: Text(_shown < _story.panels.length ? 'Next' : 'Two questions'),
    );
  }

  Widget _panels(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        header: true,
        child: Text(
          _story.title,
          textAlign: TextAlign.center,
          style: AppType.japanese(
            30,
            color: context.colors.text,
          ).copyWith(shadows: Comic.outline(context.colors.surface)),
        ),
      ),
      Text(
        _story.english,
        textAlign: TextAlign.center,
        style: context.text.titleMedium,
      ),
      const SizedBox(height: Space.lg),
      for (final (index, panel) in _story.panels.take(_shown).indexed)
        Padding(
          key: index == _shown - 1 ? _newest : null,
          padding: const EdgeInsets.only(bottom: Space.lg + 4),
          child: _Appear(
            // The first is there from the start.
            isStill: index == 0,
            child: StoryPanelView(panel: panel, showEnglish: _showEnglish),
          ),
        ),
    ],
  );

  Widget _ask(BuildContext context, int number) {
    final question = _story.questions[number];
    final chosen = _chosen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Teacher(
            width: 130,
            mood: switch (chosen) {
              null => Mood.thinking,
              final index when index == question.answer => Mood.thrilled,
              _ => Mood.surprised,
            },
            prop: chosen == null ? Prop.question : null,
          ),
        ),
        const SizedBox(height: Space.lg),
        Semantics(
          header: true,
          child: Text(
            question.ask,
            textAlign: TextAlign.center,
            style: context.text.headlineMedium,
          ),
        ),
        const SizedBox(height: Space.lg),
        for (final (index, choice) in question.choices.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.md),
            child: AnswerTile(
              key: ValueKey((number, index)),
              label: choice.text,
              picture: choice.picture,
              look: switch (chosen) {
                null => TileLook.idle,
                _ when index == question.answer => TileLook.correct,
                final picked when picked == index => TileLook.wrong,
                _ => TileLook.idle,
              },
              onTap: () => _answer(index),
            ),
          ),
        Semantics(
          liveRegion: true,
          child: Text(
            switch (chosen) {
              null => ' ',
              final index when index == question.answer => 'Correct!',
              _ =>
                'Not quite. It was: ${question.choices[question.answer].text}',
            },
            textAlign: TextAlign.center,
            style: context.text.titleMedium,
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.progress,
    required this.showEnglish,
    required this.onEnglish,
    required this.onLeave,
  });

  final double progress;
  final bool showEnglish;
  final VoidCallback? onEnglish;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.sm, Space.sm, Space.sm, 0),
    child: Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Row(
          spacing: Space.sm,
          children: [
            IconButton(
              tooltip: 'Close the story',
              onPressed: onLeave,
              icon: const Icon(Icons.close_rounded),
            ),
            Expanded(
              child: ProgressBar(
                value: progress,
                color: context.colors.primary,
                label: '${(progress * 100).round()} percent of the story',
              ),
            ),
            IconButton(
              tooltip: showEnglish ? 'Hide the English' : 'Show the English',
              isSelected: showEnglish,
              onPressed: onEnglish,
              icon: const Icon(Icons.translate_rounded),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Pops up like the next picture of a comic.
class _Appear extends StatelessWidget {
  const _Appear({required this.isStill, required this.child});

  final bool isStill;
  final Widget child;

  @override
  Widget build(BuildContext context) => isStill
      ? child
      : TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: context.motion(Motion.reward),
          curve: Curves.easeOutBack,
          builder: (_, value, child) => Transform.rotate(
            angle: 0.05 * (1 - value),
            child: Transform.scale(scale: 0.85 + 0.15 * value, child: child),
          ),
          child: child,
        );
}

class _Finished extends StatelessWidget {
  const _Finished({
    required this.story,
    required this.save,
    required this.reward,
  });

  final Story story;
  final SaveStatus save;
  final LessonReward? reward;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        height: 210,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            const Teacher(width: 170, mood: Mood.laughing, prop: Prop.fan),
            if (save == SaveStatus.saved)
              const Positioned.fill(child: Confetti()),
          ],
        ),
      ),
      const SizedBox(height: Space.lg),
      Semantics(
        header: true,
        label: 'The end',
        excludeSemantics: true,
        child: Text(
          'おしまい',
          textAlign: TextAlign.center,
          style: AppType.japanese(
            34,
            color: context.colors.text,
          ).copyWith(shadows: Comic.outline(context.colors.surface)),
        ),
      ),
      ExcludeSemantics(
        child: Text(
          'The end',
          textAlign: TextAlign.center,
          style: context.text.titleLarge,
        ),
      ),
      const SizedBox(height: Space.sm),
      Text(
        switch (reward) {
          final reward? =>
            'You read “${story.english}”. +${reward.lessonXp} XP',
          null when save == SaveStatus.failed =>
            'Your result could not be saved. Try again before you leave, or it '
                'will not count.',
          null => ' ',
        },
        textAlign: TextAlign.center,
        style: context.text.bodyLarge,
      ),
      if (reward case final reward?) ...[
        const SizedBox(height: Space.lg),
        RewardList(reward: reward),
      ],
    ],
  );
}
