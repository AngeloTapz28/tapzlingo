import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/database/app_database.dart';
import '../core/database/database_files.dart';
import '../core/design/app_colors.dart';
import '../core/design/tokens.dart';
import '../core/utils/clock.dart';
import '../features/gamification/data/daily_upkeep.dart';
import '../features/learn/data/drift_curriculum_repository.dart';
import '../features/profile/data/drift_learner_repository.dart';
import '../features/reminders/data/reminder_providers.dart';
import 'recovery_view.dart';

/// Work that must finish before any page can show: lesson content, the local
/// learner, saved settings (so the theme does not flash) and the streak.
final bootstrapProvider = FutureProvider<void>((ref) async {
  await ref.watch(databaseProvider).checkHealth();
  await ref.watch(curriculumRepositoryProvider).syncBundledContent();
  await ref.watch(learnerRepositoryProvider).ensureProfile();
  await ref.read(settingsProvider.future);
  await ref.read(dailyUpkeepProvider)();
});

/// Copies the database once a day, after the app has started. A failed copy
/// must not bother the learner: the next start tries again.
final backupProvider = FutureProvider<void>((ref) async {
  final today = ref.watch(todayProvider);
  await ref.watch(bootstrapProvider.future);
  await ref
      .read(databaseFilesProvider)
      ?.backUp(ref.read(databaseProvider), today);
});

class BootstrapGate extends ConsumerWidget {
  const BootstrapGate({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A new day can start while the app is open or in the background.
    ref.listen(todayProvider, (_, _) => ref.read(dailyUpkeepProvider)());
    // Listening keeps both of these running for as long as the app does.
    ref
      ..listen(reminderSyncProvider, (_, _) {})
      ..listen(backupProvider, (_, _) {});
    return switch (ref.watch(bootstrapProvider)) {
      AsyncData() => child,
      AsyncError(isLoading: false, :final error) => Navigator(
        // The app's own navigator only exists once it has started, and the
        // questions asked here need one.
        key: ObjectKey(error),
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => Scaffold(body: RecoveryView(error: error)),
        ),
      ),
      _ => const _Splash(),
    };
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(Space.xl),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Corner.hero),
                child: Image.asset(
                  'assets/brand/logo.jpg',
                  width: 480,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            const SizedBox(height: Space.lg),
            Text(
              'Tapzlingo',
              style: context.text.headlineMedium?.copyWith(
                color: context.colors.primary,
              ),
            ),
            Text(
              'Your Japanese learning adventure.',
              style: context.text.bodyLarge,
            ),
          ],
        ),
      ),
    ),
  );
}
