import 'package:material_ui/material_ui.dart';

import '../design/app_colors.dart';
import '../design/tokens.dart';

class ProgressBar extends StatelessWidget {
  const ProgressBar({
    required this.value,
    required this.label,
    this.color,
    this.track,
    this.height = 12,
    super.key,
  });

  final double value;

  /// Read by screen readers.
  final String label;
  final Color? color;
  final Color? track;
  final double height;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: value.clamp(0, 1).toDouble()),
    duration: context.motion(Motion.reward),
    curve: Motion.curve,
    builder: (context, shown, _) => LinearProgressIndicator(
      value: shown,
      minHeight: height,
      borderRadius: BorderRadius.circular(height),
      color: color ?? context.colors.primary,
      backgroundColor: track ?? context.colors.muted,
      semanticsLabel: label,
    ),
  );
}
