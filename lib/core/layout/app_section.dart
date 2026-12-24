import 'package:material_ui/material_ui.dart';

/// The five main sections, in navigation order. The router builds one branch
/// for each, so this order is the single source of truth.
enum AppSection {
  home('Home', '/home', Icons.cottage_outlined, Icons.cottage_rounded),
  learn('Learn', '/learn', Icons.menu_book_outlined, Icons.menu_book_rounded),
  practice('Practice', '/practice', Icons.style_outlined, Icons.style_rounded),
  leaderboard(
    'Leaderboard',
    '/leaderboard',
    Icons.emoji_events_outlined,
    Icons.emoji_events_rounded,
  ),
  profile(
    'Profile',
    '/profile',
    Icons.person_outline_rounded,
    Icons.person_rounded,
  );

  const AppSection(this.label, this.path, this.icon, this.selectedIcon);

  final String label;
  final String path;
  final IconData icon;
  final IconData selectedIcon;
}
