import 'package:material_ui/material_ui.dart';

import '../design/app_colors.dart';
import '../design/tokens.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.title,
    this.action,
    this.padding = const EdgeInsets.all(Space.xl - 4),
    super.key,
  });

  /// Room for a full-size tap target beside the title.
  static const _actionHeight = 48.0;

  final Widget child;
  final String? title;
  final Widget? action;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Corner.card),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      // Material, not a plain box, so ink ripples inside the card are visible.
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Corner.card),
          side: BorderSide(color: colors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: action == null ? padding : padding.copyWith(top: Space.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title != null)
                Padding(
                  padding: EdgeInsets.only(
                    bottom: action == null ? Space.md : 0,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: action == null ? 0 : _actionHeight,
                    ),
                    // Wraps the action below the title when text is large.
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      runAlignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: Space.md,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(title!, style: context.text.titleLarge),
                        ),
                        ?action,
                      ],
                    ),
                  ),
                ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
