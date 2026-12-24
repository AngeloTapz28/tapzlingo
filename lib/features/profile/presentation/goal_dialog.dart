import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/tokens.dart';
import '../data/drift_learner_repository.dart';
import '../domain/learner.dart';

Future<void> showGoalDialog(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const _GoalDialog());

class _GoalDialog extends ConsumerWidget {
  const _GoalDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final current = ref.watch(settingsProvider).value?.goal;
    return SimpleDialog(
      title: const Text('Choose a daily goal'),
      contentPadding: const EdgeInsets.all(Space.lg),
      children: [
        for (final goal in DailyGoal.values)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.sm),
            child: Material(
              color: goal == current ? colors.primarySoft : colors.background,
              borderRadius: BorderRadius.circular(Corner.control),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                autofocus: goal == current,
                selected: goal == current,
                selectedColor: colors.text,
                title: Text(goal.label, style: context.text.titleMedium),
                subtitle: Text(
                  goal.description,
                  style: context.text.bodySmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                trailing: Text('${goal.xp} XP', style: context.text.titleSmall),
                onTap: () async {
                  final navigator = Navigator.of(context);
                  await ref.read(learnerRepositoryProvider).setGoal(goal);
                  navigator.pop();
                },
              ),
            ),
          ),
      ],
    );
  }
}
