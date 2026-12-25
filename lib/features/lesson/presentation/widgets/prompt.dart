import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/comic.dart';
import '../../../audio/presentation/tap_to_hear.dart';
import '../../../learn/presentation/pictures/word_picture.dart';
import 'answer_tile.dart';

/// The question itself, sized to suit one character or a whole sentence.
class Prompt extends StatelessWidget {
  const Prompt({
    required this.text,
    this.hint,
    this.speech,
    this.picture,
    super.key,
  });

  /// The word whose picture is shown above the text.
  final String? picture;

  final String text;
  final String? hint;

  /// Said when the text is tapped.
  final String? speech;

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
          if (picture case final picture?) ...[
            WordPicture(picture, size: 116),
            const SizedBox(height: Space.sm),
          ],
          TapToHear(
            japanese: speech,
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: style.copyWith(
                shadows: Comic.outline(context.colors.surface),
              ),
            ),
          ),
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
