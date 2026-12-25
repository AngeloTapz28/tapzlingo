import 'package:material_ui/material_ui.dart';

import '../design/tokens.dart';
import '../layout/breakpoints.dart';

/// Scrolling page body with a readable maximum width.
class PageScroll extends StatelessWidget {
  const PageScroll({
    required this.child,
    this.footer,
    this.maxWidth = 720,
    super.key,
  });

  final Widget child;

  /// Comes after [child] and reaches the edges of the screen.
  final Widget? footer;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final compact = ScreenSize.of(context) == ScreenSize.compact;
    final gutter = compact ? Space.lg : Space.xxl;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                gutter,
                compact ? Space.lg : Space.xl,
                gutter,
                footer == null ? Space.xxl : Space.sm,
              ),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: child,
                ),
              ),
            ),
            ?footer,
          ],
        ),
      ),
    );
  }
}
