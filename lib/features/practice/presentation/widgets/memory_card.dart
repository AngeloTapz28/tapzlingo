import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/practice_book.dart';
import '../../domain/review_state.dart';

/// How well everything learned so far is remembered.
class MemoryCard extends StatelessWidget {
  const MemoryCard({required this.book, super.key});

  final PracticeBook book;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Color color(Memory memory) => switch (memory) {
      Memory.learning => colors.accent,
      Memory.growing => colors.yolk,
      Memory.strong => colors.primary,
    };
    return AppCard(
      title: 'Your memory',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Corner.control),
              child: SizedBox(
                height: 14,
                child: Row(
                  // A coloured box has no height of its own.
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final memory in Memory.values)
                      if (book.memoryCount(memory) case final count
                          when count > 0)
                        Expanded(
                          flex: count,
                          child: ColoredBox(color: color(memory)),
                        ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: Space.md),
          for (final memory in Memory.values)
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Space.xs),
                child: Row(
                  spacing: Space.sm,
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: color(memory),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Expanded(
                      child: Text(memory.label, style: context.text.bodyLarge),
                    ),
                    Text(
                      '${book.memoryCount(memory)}',
                      style: context.text.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
