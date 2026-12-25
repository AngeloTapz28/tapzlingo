import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/learn/presentation/places/backdrop.dart';
import '../../features/learn/presentation/places/place.dart';
import '../design/app_colors.dart';
import 'app_section.dart';
import 'breakpoints.dart';
import 'sidebar.dart';

/// Each section has scenery of its own.
Scenery sceneryOf(AppSection section) => (
  place: switch (section) {
    AppSection.home => Place.school,
    AppSection.learn => Place.fuji,
    AppSection.practice => Place.temple,
    AppSection.leaderboard => Place.festival,
    AppSection.profile => Place.seaside,
  },
  isAutumn: false,
);

/// Bottom bar on phones, sidebar on anything wider.
class AdaptiveShell extends StatelessWidget {
  const AdaptiveShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  /// Choosing the section you are already in returns to its first page.
  void _go(int index) =>
      shell.goBranch(index, initialLocation: index == shell.currentIndex);

  static const _digits = [
    LogicalKeyboardKey.digit1,
    LogicalKeyboardKey.digit2,
    LogicalKeyboardKey.digit3,
    LogicalKeyboardKey.digit4,
    LogicalKeyboardKey.digit5,
  ];

  @override
  Widget build(BuildContext context) {
    final compact = ScreenSize.of(context) == ScreenSize.compact;
    final isApple = switch (Theme.of(context).platform) {
      TargetPlatform.macOS || TargetPlatform.iOS => true,
      _ => false,
    };
    return CallbackShortcuts(
      bindings: {
        for (final (index, key) in _digits.indexed)
          SingleActivator(key, control: !isApple, meta: isApple): () =>
              _go(index),
      },
      child: Focus(
        autofocus: true,
        skipTraversal: true,
        child: Scaffold(
          // The Row is always present so that resizing the window across a
          // breakpoint keeps the current page and its scroll position.
          body: Row(
            children: [
              if (!compact)
                Sidebar(selected: shell.currentIndex, onSelect: _go),
              Expanded(
                key: const ValueKey('content'),
                child: Backdrop(
                  scenery: sceneryOf(AppSection.values[shell.currentIndex]),
                  child: shell,
                ),
              ),
            ],
          ),
          bottomNavigationBar: compact
              ? _TopLine(
                  child: NavigationBar(
                    selectedIndex: shell.currentIndex,
                    onDestinationSelected: _go,
                    destinations: [
                      for (final section in AppSection.values)
                        NavigationDestination(
                          icon: Icon(section.icon),
                          selectedIcon: Icon(section.selectedIcon),
                          // The full word breaks in two on the narrowest phones.
                          label:
                              section == AppSection.leaderboard &&
                                  MediaQuery.sizeOf(context).width < 360
                              ? 'Ranking'
                              : section.label,
                        ),
                    ],
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _TopLine extends StatelessWidget {
  const _TopLine({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      border: Border(top: BorderSide(color: context.colors.ink, width: 2.5)),
    ),
    child: child,
  );
}
