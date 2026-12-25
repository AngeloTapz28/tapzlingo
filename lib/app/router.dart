import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/app_colors.dart';
import '../core/design/tokens.dart';
import '../core/layout/adaptive_shell.dart';
import '../core/layout/app_section.dart';
import '../core/widgets/status_views.dart';
import '../features/gamification/presentation/achievements_page.dart';
import '../features/gamification/presentation/attendance_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/leaderboard/presentation/leaderboard_page.dart';
import '../features/learn/presentation/chart_page.dart';
import '../features/learn/presentation/learn_page.dart';
import '../features/learn/presentation/lesson_page.dart';
import '../features/learn/presentation/places/backdrop.dart';
import '../features/learn/presentation/stamps/travel_book_page.dart';
import '../features/learn/presentation/word_list_page.dart';
import '../features/lesson/application/lesson_player.dart';
import '../features/lesson/presentation/lesson_player_page.dart';
import '../features/practice/domain/practice_book.dart';
import '../features/practice/presentation/practice_page.dart';
import '../features/practice/presentation/speed_round_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/profile/presentation/settings_page.dart';
import '../features/stories/presentation/stories_page.dart';
import '../features/stories/presentation/story_page.dart';

Widget _page(AppSection section) => switch (section) {
  AppSection.home => const HomePage(),
  AppSection.learn => const LearnPage(),
  AppSection.practice => const PracticePage(),
  AppSection.leaderboard => const LeaderboardPage(),
  AppSection.profile => const ProfilePage(),
};

final routerProvider = Provider<GoRouter>((ref) {
  FutureOr<bool> mayLeave(BuildContext _, GoRouterState _) =>
      ref.read(leaveGuardProvider).mayLeave();
  final router = GoRouter(
    initialLocation: AppSection.home.path,
    errorBuilder: (context, _) => Scaffold(
      body: MessageView(
        title: 'Page not found',
        message: 'This link does not lead anywhere in Tapzlingo.',
        actionLabel: 'Go to Home',
        onAction: () => context.go(AppSection.home.path),
      ),
    ),
    routes: [
      GoRoute(
        path: '/play/:id',
        onExit: mayLeave,
        pageBuilder: (context, state) => _fadeUp(
          context,
          state,
          LessonPlayerPage(request: PlayLesson(state.pathParameters['id']!)),
        ),
      ),
      GoRoute(
        path: '/review/:mode',
        onExit: mayLeave,
        redirect: (_, state) =>
            PracticeMode.values.asNameMap()[state.pathParameters['mode']] ==
                null
            ? AppSection.practice.path
            : null,
        pageBuilder: (context, state) => _fadeUp(
          context,
          state,
          LessonPlayerPage(
            request: PlayPractice(
              PracticeMode.values.byName(state.pathParameters['mode']!),
            ),
          ),
        ),
      ),
      _subPage('/speed', const SpeedRoundPage()),
      GoRoute(
        path: '/story/:id',
        pageBuilder: (context, state) => _fadeUp(
          context,
          state,
          StoryPage(storyId: state.pathParameters['id']!),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AdaptiveShell(shell: shell),
        branches: [
          for (final section in AppSection.values)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: section.path,
                  builder: (_, _) => _page(section),
                  routes: [
                    if (section == AppSection.home)
                      _subPage('attendance', const AttendancePage(), section),
                    if (section == AppSection.profile) ...[
                      _subPage(
                        'achievements',
                        const AchievementsPage(),
                        section,
                      ),
                      _subPage('settings', const SettingsPage(), section),
                    ],
                    if (section == AppSection.learn) ...[
                      for (final (path, page) in const [
                        ('chart', ChartPage()),
                        ('words', WordListPage()),
                        ('stories', StoriesPage()),
                        ('travel-book', TravelBookPage()),
                      ])
                        _subPage(path, page, section),
                      GoRoute(
                        path: 'lesson/:id',
                        pageBuilder: (context, state) => _fadeUp(
                          context,
                          state,
                          LessonPage(lessonId: state.pathParameters['id']!),
                          section,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

GoRoute _subPage(String path, Widget page, [AppSection? section]) => GoRoute(
  path: path,
  pageBuilder: (context, state) => _fadeUp(context, state, page, section),
);

/// Pages inside a section keep its scenery. The others bring their own.
Page<void> _fadeUp(
  BuildContext context,
  GoRouterState state,
  Widget child, [
  AppSection? section,
]) => CustomTransitionPage(
  key: state.pageKey,
  transitionDuration: context.motion(Motion.transition),
  reverseTransitionDuration: context.motion(Motion.transition),
  // Opaque backing, so the lesson list does not show through mid-fade.
  child: ColoredBox(
    color: context.colors.background,
    child: section == null
        ? child
        : Backdrop(scenery: sceneryOf(section), child: child),
  ),
  transitionsBuilder: (_, animation, _, child) {
    final curved = CurvedAnimation(parent: animation, curve: Motion.curve);
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.03),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  },
);
