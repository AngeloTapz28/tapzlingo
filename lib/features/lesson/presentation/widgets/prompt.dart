import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';
import 'answer_tile.dart';

/// The question itself, sized to suit one character or a whole sentence.
class Prompt extends StatelessWidget {
  const Prompt({required this.text, this.hint, super.key});

  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final style = isJapanese(text)
        ? AppType.japanese(switch (text.length) {
            1 => 88,
            _ when isOneCharacter(text) => 76,
            <= 6 => 40,
            _ => 26,
          }).copyWith(height: 1.3)
        : AppType.style(text.length <= 8 ? 44 : 24, FontWeight.w800);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.lg),
      child: Column(
        children: [
          Text(text, textAlign: TextAlign.center, style: style),
          if (hint != null) ...[
            const SizedBox(height: Space.xs),
            Text(
              hint!,
              textAlign: TextAlign.center,
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
