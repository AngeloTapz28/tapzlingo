import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';

enum TileLook { idle, selected, correct, wrong, spent }

final _japanese = RegExp('[ぁ-ゖァ-ヶ一-龯]');

bool isJapanese(String text) => _japanese.hasMatch(text);

/// A single character, or a pair such as きゃ that is read as one.
bool isOneCharacter(String text) =>
    isJapanese(text) &&
    (text.length == 1 || text.length == 2 && 'ゃゅょャュョ'.contains(text[1]));

/// The tappable tile every exercise is built from.
class AnswerTile extends StatelessWidget {
  const AnswerTile({
    required this.label,
    required this.look,
    required this.onTap,
    this.number,
    this.reading,
    this.fontSize = 18,
    this.expand = true,
    super.key,
  });

  final String label;
  final String? reading;
  final TileLook look;
  final VoidCallback? onTap;

  /// The keyboard shortcut, shown on larger screens.
  final int? number;
  final double fontSize;

  /// False for word tiles that are only as wide as their text.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (fill, edge) = switch (look) {
      TileLook.idle => (colors.surface, colors.line),
      TileLook.selected => (colors.yolkSoft, colors.yolk),
      TileLook.correct => (colors.primarySoft, colors.primary),
      TileLook.wrong => (colors.accentSoft, colors.accent),
      TileLook.spent => (colors.muted, colors.muted),
    };
    // An icon as well as a colour, for learners who cannot tell them apart.
    final icon = switch (look) {
      TileLook.correct => Icons.check_rounded,
      TileLook.wrong => Icons.close_rounded,
      _ => null,
    };
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: isJapanese(label)
          ? AppType.japanese(
              fontSize,
              color: look == TileLook.spent ? colors.textMuted : colors.text,
            )
          : AppType.style(fontSize, FontWeight.w700).copyWith(
              color: look == TileLook.spent ? colors.textMuted : colors.text,
            ),
    );
    final content = reading == null
        ? isOneCharacter(label)
              ? FittedBox(fit: BoxFit.scaleDown, child: text)
              : text
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              text,
              Text(
                reading!,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
            ],
          );
    return Semantics(
      button: true,
      selected: look == TileLook.selected,
      enabled: onTap != null,
      hint: switch (look) {
        TileLook.correct => 'correct',
        TileLook.wrong => 'wrong',
        TileLook.spent => 'already used',
        _ => null,
      },
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Corner.control + 2),
          side: BorderSide(color: edge, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52, minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.md,
                vertical: Space.sm,
              ),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Equal ends keep the label centred.
                  if (expand)
                    SizedBox(
                      width: 24,
                      child: number == null
                          ? null
                          : ExcludeSemantics(
                              child: Text(
                                '$number',
                                style: context.text.labelMedium?.copyWith(
                                  color: colors.textMuted,
                                ),
                              ),
                            ),
                    ),
                  if (expand)
                    Expanded(child: content)
                  else
                    Flexible(child: content),
                  if (expand)
                    SizedBox(
                      width: 24,
                      child: icon == null
                          ? null
                          : Icon(icon, size: 22, color: colors.text),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
