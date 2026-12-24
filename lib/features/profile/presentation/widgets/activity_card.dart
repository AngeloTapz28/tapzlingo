import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../gamification/data/drift_progress_repository.dart';
import 'week_chart.dart';

/// Weekly activity, with earlier weeks a step away.
class ActivityCard extends ConsumerStatefulWidget {
  const ActivityCard({
    required this.today,
    required this.firstDay,
    required this.goal,
    super.key,
  });

  final LocalDate today;

  /// The learner's first day of study, or null before it.
  final LocalDate? firstDay;
  final int goal;

  @override
  ConsumerState<ActivityCard> createState() => _ActivityCardState();
}

class _ActivityCardState extends ConsumerState<ActivityCard> {
  int _weeksAgo = 0;

  @override
  Widget build(BuildContext context) {
    final monday = widget.today.startOfWeek.addDays(-7 * _weeksAgo);
    final week = ref.watch(weekXpProvider(monday));
    final total = week.value?.values.fold<int>(0, (sum, xp) => sum + xp);
    final hasEarlier = (widget.firstDay ?? widget.today).compareTo(monday) < 0;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, Space.sm, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(switch (_weeksAgo) {
                        0 => 'This week',
                        1 => 'Last week',
                        _ => '$_weeksAgo weeks ago',
                      }, style: context.text.titleLarge),
                    ),
                    Text(
                      total == null ? '' : '$total XP in total',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Earlier week',
                onPressed: hasEarlier
                    ? () => setState(() => _weeksAgo++)
                    : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                tooltip: 'Later week',
                onPressed: _weeksAgo > 0
                    ? () => setState(() => _weeksAgo--)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: Space.md),
          if (week.hasError)
            TextButton(
              onPressed: () => ref.invalidate(weekXpProvider(monday)),
              child: const Text('Could not load this week. Try again'),
            )
          else
            WeekChart(
              monday: monday,
              today: widget.today,
              xp: week.value ?? const {},
              goal: widget.goal,
            ),
        ],
      ),
    );
  }
}
