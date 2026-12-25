import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/app_theme.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/comic.dart';
import '../../../core/widgets/section_page.dart';
import '../../../core/widgets/status_views.dart';
import '../../learn/data/drift_curriculum_repository.dart';
import '../../learn/presentation/places/backdrop.dart';
import '../data/story_repository.dart';
import '../domain/story.dart';
import 'widgets/story_panel_view.dart';

class StoriesPage extends ConsumerWidget {
  const StoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stories = ref.watch(storiesProvider);
    if (stories.hasError) {
      return MessageView(
        title: 'The stories could not be loaded',
        message: 'Your progress is safe. Try loading them again.',
        actionLabel: 'Try again',
        onAction: () => ref.invalidate(storiesProvider),
      );
    }
    if (!stories.hasValue) return const PageSkeleton();
    final read = ref.watch(readStoriesProvider).value ?? const {};
    final units = {
      for (final unit in ref.watch(courseProvider).value?.units ?? const [])
        unit.id: unit.title as String,
    };
    return SectionPage(
      title: 'Stories',
      backLabel: 'All lessons',
      backPath: '/learn',
      children: [
        Text(
          'Short comics with the egg teacher. Read them in any order.',
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.textMuted,
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 560 ? 2 : 1;
            final width =
                (constraints.maxWidth - Space.lg * (columns - 1)) / columns;
            return Wrap(
              spacing: Space.lg,
              runSpacing: Space.lg,
              children: [
                for (final story in stories.requireValue)
                  SizedBox(
                    width: width.floorToDouble(),
                    child: _StoryCard(
                      story: story,
                      isRead: read.contains(story.id),
                      unit: units[story.unitId],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({
    required this.story,
    required this.isRead,
    required this.unit,
  });

  final Story story;
  final bool isRead;
  final String? unit;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label:
        '${story.english}. '
        '${unit == null ? '' : 'Words from $unit. '}${isRead ? 'Read' : 'Not read yet'}',
    excludeSemantics: true,
    child: ComicTile(
      radius: Corner.card,
      onTap: () => context.push('/story/${story.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 150,
            child: Stack(
              children: [
                Positioned.fill(child: PlaceView(scenery: story.cover)),
                Align(
                  alignment: const Alignment(-0.5, 1),
                  child: StoryActorView(
                    actor: story.panels.first.actors.firstWhere(
                      (actor) => actor.who == StoryActor.teacher,
                    ),
                  ),
                ),
                Align(
                  alignment: const Alignment(0.6, 0.95),
                  child: StoryActorView(
                    actor: StoryActor(who: story.coverPicture, x: 0, size: 88),
                  ),
                ),
              ],
            ),
          ),
          Container(height: Comic.line, color: context.colors.ink),
          Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Row(
              spacing: Space.md,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        story.title,
                        style: AppType.japanese(21, color: context.colors.text),
                      ),
                      Text(story.english, style: context.text.titleSmall),
                      if (unit != null)
                        Text(
                          'Words from $unit',
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  isRead
                      ? Icons.check_circle_rounded
                      : Icons.auto_stories_rounded,
                  color: isRead
                      ? context.colors.primary
                      : context.colors.textMuted,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
