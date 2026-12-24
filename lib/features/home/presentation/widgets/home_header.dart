import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/widgets/brand.dart';
import '../../domain/dashboard.dart';

class HomeHeader extends ConsumerWidget {
  const HomeHeader({required this.dashboard, super.key});

  final Dashboard dashboard;

  static (String, String) _greeting(int hour) => switch (hour) {
    >= 4 && < 11 => ('おはよう', 'Good morning'),
    >= 11 && < 18 => ('こんにちは', 'Good afternoon'),
    _ => ('こんばんは', 'Good evening'),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (japanese, english) = _greeting(ref.watch(clockProvider)().hour);
    final streak = dashboard.streak;
    final line = streak.atRisk
        ? 'A lesson or practice today keeps your streak going.'
        : dashboard.goalReached
        ? 'Today\'s goal is done. Nice work!'
        : '$japanese means "${english.toLowerCase()}".';
    return Row(
      children: [
        // The sidebar already shows the logo on wider screens.
        if (ScreenSize.of(context) == ScreenSize.compact) ...[
          const MascotFace(size: 52),
          const SizedBox(width: Space.md),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$japanese, ${dashboard.profile.name}!',
                style: context.text.headlineSmall,
              ),
              Text(
                line,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
