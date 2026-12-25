import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/comic.dart';
import '../../../learn/presentation/pictures/word_picture.dart';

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
    this.picture,
    this.fontSize = 18,
    this.expand = true,
    super.key,
  });

  final String label;
  final String? reading;

  /// The word whose picture is shown above the label.
  final String? picture;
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
    final fill = switch (look) {
      TileLook.idle => colors.surface,
      TileLook.selected => colors.yolk,
      TileLook.correct => colors.right,
      TileLook.wrong => colors.wrong,
      TileLook.spent => colors.muted,
    };
    // An icon as well as a colour, for learners who cannot tell them apart.
    final icon = switch (look) {
      TileLook.correct => Icons.check_rounded,
      TileLook.wrong => Icons.close_rounded,
      _ => null,
    };
    final onFill = switch (look) {
      TileLook.selected => AppColors.onWarm,
      TileLook.spent => colors.textMuted,
      _ => colors.text,
    };
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: isJapanese(label)
          ? AppType.japanese(fontSize, color: onFill)
          : AppType.style(fontSize, FontWeight.w700).copyWith(color: onFill),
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
                style: context.text.bodyMedium?.copyWith(color: onFill),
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
      child: _Reaction(
        look: look,
        child: ComicTile(
          color: fill,
          isRaised: look != TileLook.spent,
          onTap: onTap,
          child: picture == null
              ? _row(context, content, icon, onFill)
              : _card(context, content, icon, onFill),
        ),
      ),
    );
  }

  Widget _number(BuildContext context, Color color) => ExcludeSemantics(
    child: Text(
      '$number',
      style: context.text.labelMedium?.copyWith(color: color),
    ),
  );

  Widget _row(
    BuildContext context,
    Widget content,
    IconData? icon,
    Color onFill,
  ) => ConstrainedBox(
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
              child: number == null ? null : _number(context, onFill),
            ),
          if (expand) Expanded(child: content) else Flexible(child: content),
          if (expand)
            SizedBox(
              width: 24,
              child: icon == null ? null : Icon(icon, size: 22, color: onFill),
            ),
        ],
      ),
    ),
  );

  Widget _card(
    BuildContext context,
    Widget content,
    IconData? icon,
    Color onFill,
  ) => Stack(
    children: [
      Padding(
        padding: const EdgeInsets.all(Space.sm),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: Space.xs + 2,
          children: [
            WordPicture(picture!, size: 84),
            Center(child: content),
          ],
        ),
      ),
      if (number != null)
        Positioned(left: 10, top: 6, child: _number(context, onFill)),
      if (icon != null)
        Positioned(
          right: 6,
          top: 6,
          child: Icon(icon, size: 26, color: onFill),
        ),
    ],
  );
}

/// A little hop for the right answer, and a shake of the head for a wrong one.
class _Reaction extends StatelessWidget {
  const _Reaction({required this.look, required this.child});

  final TileLook look;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(
      end: look == TileLook.correct || look == TileLook.wrong ? 1 : 0,
    ),
    duration: context.motion(Motion.reward),
    builder: (_, value, child) => switch (look) {
      TileLook.correct => Transform.scale(
        scale: 1 + 0.05 * math.sin(value * math.pi),
        child: child,
      ),
      TileLook.wrong => Transform.translate(
        offset: Offset(7 * math.sin(value * 4 * math.pi) * (1 - value), 0),
        child: child,
      ),
      _ => Transform.translate(offset: Offset.zero, child: child),
    },
    child: child,
  );
}
