import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';
import '../../domain/practice_book.dart';

void startPractice(BuildContext context, PracticeMode mode) =>
    context.push('/review/${mode.name}');

class PracticeTile extends StatelessWidget {
  const PracticeTile({
    required this.mode,
    required this.detail,
    required this.isOpen,
    super.key,
  });

  final PracticeMode mode;
  final String detail;
  final bool isOpen;

  /// Topics show what they teach, activities show an icon.
  Widget _symbol(Color color) => switch (mode) {
    PracticeMode.hiragana => Text(
      'あ',
      style: AppType.japanese(26, color: color),
    ),
    PracticeMode.katakana => Text(
      'ア',
      style: AppType.japanese(26, color: color),
    ),
    PracticeMode.words => Text('語', style: AppType.japanese(26, color: color)),
    PracticeMode.grammar => Text(
      '文',
      style: AppType.japanese(26, color: color),
    ),
    PracticeMode.kanji => Text('字', style: AppType.japanese(26, color: color)),
    PracticeMode.conversations => Icon(Icons.forum_rounded, color: color),
    PracticeMode.writing => Icon(Icons.draw_rounded, color: color),
    PracticeMode.review => Icon(Icons.event_repeat_rounded, color: color),
    PracticeMode.mistakes => Icon(Icons.healing_rounded, color: color),
    PracticeMode.flashcards => Icon(Icons.style_rounded, color: color),
    PracticeMode.listening => Icon(Icons.hearing_rounded, color: color),
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      enabled: isOpen,
      child: Material(
        color: isOpen ? colors.surface : colors.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Corner.card),
          side: BorderSide(color: colors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isOpen ? () => startPractice(context, mode) : null,
          child: Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isOpen ? colors.yolkSoft : colors.muted,
                      borderRadius: BorderRadius.circular(Corner.control),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _symbol(isOpen ? colors.text : colors.textMuted),
                    ),
                  ),
                ),
                const SizedBox(height: Space.md),
                Text(
                  mode.title,
                  style: context.text.titleMedium?.copyWith(
                    color: isOpen ? null : colors.textMuted,
                  ),
                ),
                Text(
                  detail,
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
