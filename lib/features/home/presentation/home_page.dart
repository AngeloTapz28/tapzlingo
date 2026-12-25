import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/tokens.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/utils/clock.dart';
import '../../../core/widgets/page_scroll.dart';
import '../../../core/widgets/status_views.dart';
import '../../practice/data/drift_review_repository.dart';
import '../domain/dashboard.dart';
import 'dashboard_provider.dart';
import 'widgets/continue_card.dart';
import 'widgets/due_card.dart';
import 'widgets/home_header.dart';
import 'widgets/lesson_cards.dart';
import 'widgets/progress_cards.dart';
import 'widgets/quests_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(dashboardProvider)) {
        AsyncValue(:final value?) => _HomeView(dashboard: value),
        AsyncError() => MessageView(
          title: 'Your dashboard could not be loaded',
          message: 'Nothing you have learned is lost. Try loading it again.',
          actionLabel: 'Try again',
          onAction: () => retryDashboard(ref),
        ),
        _ => const PageSkeleton(),
      };
}

class _HomeView extends ConsumerWidget {
  const _HomeView({required this.dashboard});

  final Dashboard dashboard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = dashboard;
    // Loads after the rest of the page: reviews are a bonus, not a must.
    final due = ref.watch(practiceBookProvider).value?.dueCount(d.today) ?? 0;
    final review = [if (due > 0) DueCard(count: due)];
    final header = HomeHeader(dashboard: d);
    final hero = ContinueCard(
      course: d.course,
      hour: ref.watch(clockProvider)().hour,
      isGoalReached: d.goalReached,
    );
    final journey = JourneyCard(course: d.course);
    final goal = GoalCard(dashboard: d);
    final streak = StreakCard(dashboard: d);
    final level = LevelCard(dashboard: d);
    final quests = QuestsCard(quests: d.quests);
    final recent = RecentCard(items: d.recentItems);
    final upcoming = UpcomingCard(lessons: d.course.upcoming(3));

    return switch (ScreenSize.of(context)) {
      ScreenSize.compact => PageScroll(
        child: _Stack([
          header, hero, ...review, goal, streak, quests, journey, level, //
          upcoming, recent,
        ]),
      ),
      ScreenSize.medium => PageScroll(
        maxWidth: 960,
        child: _Stack([
          header,
          hero,
          ...review,
          journey,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _Stack([goal, quests, recent])),
              const SizedBox(width: Space.lg),
              Expanded(child: _Stack([streak, level, upcoming])),
            ],
          ),
        ]),
      ),
      ScreenSize.expanded => PageScroll(
        maxWidth: 1240,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Stack([
                header,
                hero,
                ...review,
                journey,
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: upcoming),
                    const SizedBox(width: Space.lg),
                    Expanded(child: recent),
                  ],
                ),
              ]),
            ),
            const SizedBox(width: Space.xl),
            SizedBox(width: 336, child: _Stack([goal, streak, quests, level])),
          ],
        ),
      ),
    };
  }
}

/// A column with the standard gap between cards.
class _Stack extends StatelessWidget {
  const _Stack(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Space.lg,
    children: children,
  );
}
