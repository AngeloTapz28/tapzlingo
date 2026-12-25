import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../data/speed_record_repository.dart';

/// Opens the speed round.
class SpeedCard extends ConsumerWidget {
  const SpeedCard({required this.canPlay, super.key});

  final bool canPlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final best = ref.watch(speedRecordProvider).value ?? 0;
    return AppCard(
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: Space.lg,
        runSpacing: Space.md,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: Space.lg,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.accentSoft,
                  borderRadius: BorderRadius.circular(Corner.control),
                ),
                child: Icon(Icons.timer_rounded, color: colors.text),
              ),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Speed round', style: context.text.titleMedium),
                    Text(
                      !canPlay
                          ? 'Finish another lesson to play'
                          : best > 0
                          ? 'Your best: $best in 60 seconds'
                          : 'How many can you get in 60 seconds?',
                      style: context.text.bodyMedium?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          FilledButton(
            onPressed: canPlay ? () => context.push('/speed') : null,
            child: const Text('Play'),
          ),
        ],
      ),
    );
  }
}
