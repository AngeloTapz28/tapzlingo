import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/design/app_theme.dart';
import '../features/profile/data/drift_learner_repository.dart';
import '../features/profile/domain/learner.dart';
import 'bootstrap.dart';
import 'router.dart';

class TapzlingoApp extends ConsumerWidget {
  const TapzlingoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Tapzlingo',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    themeMode: switch (ref.watch(settingsProvider).value?.theme) {
      ThemeChoice.light => ThemeMode.light,
      ThemeChoice.dark => ThemeMode.dark,
      _ => ThemeMode.system,
    },
    routerConfig: ref.watch(routerProvider),
    builder: (_, child) => BootstrapGate(child: child!),
  );
}
