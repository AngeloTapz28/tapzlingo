import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../../gamification/domain/daily_quest.dart';

class QuestsCard extends StatelessWidget {
  const QuestsCard({required this.quests, super.key});

  final List<DailyQuest> quests;

  @override
  Widget build(BuildContext context) => AppCard(
    title: 'Today\'s homework',
    action: Text(
      '+${DailyQuest.xpReward} XP each',
      style: context.text.titleSmall,
    ),
    child: Column(
      spacing: Space.lg,
      children: [for (final quest in quests) _QuestRow(quest: quest)],
    ),
  );
}

class _QuestRow extends StatelessWidget {
  const _QuestRow({required this.quest});

  final DailyQuest quest;

  IconData get _icon => switch (quest.kind) {
    QuestKind.lessons => Icons.menu_book_rounded,
    QuestKind.newItems => Icons.translate_rounded,
    QuestKind.perfect => Icons.star_rounded,
    QuestKind.repeat => Icons.replay_rounded,
    QuestKind.practice => Icons.style_rounded,
    QuestKind.xp => Icons.bolt_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: quest.isComplete ? colors.primarySoft : colors.yolkSoft,
            borderRadius: BorderRadius.circular(Corner.control),
          ),
          child: Icon(
            quest.isComplete ? Icons.check_rounded : _icon,
            color: quest.isComplete ? colors.primary : colors.text,
          ),
        ),
        const SizedBox(width: Space.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(quest.title, style: context.text.titleMedium),
                  ),
                  Text(
                    '${quest.shown}/${quest.target}',
                    style: context.text.labelMedium?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.xs),
              ProgressBar(
                value: quest.progress,
                height: 8,
                color: quest.isComplete ? colors.primary : colors.accent,
                label: '${quest.title}, ${quest.shown} of ${quest.target}',
              ),
            ],
          ),
        ),
      ],
    );
  }
}
