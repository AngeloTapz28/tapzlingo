import 'package:material_ui/material_ui.dart';

import '../design/tokens.dart';
import '../layout/breakpoints.dart';

/// Scrolling page body with a readable maximum width.
class PageScroll extends StatelessWidget {
  const PageScroll({required this.child, this.maxWidth = 720, super.key});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final compact = ScreenSize.of(context) == ScreenSize.compact;
    final gutter = compact ? Space.lg : Space.xxl;
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          gutter,
          compact ? Space.lg : Space.xl,
          gutter,
          Space.xxl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: child,
          ),
        ),
      ),
    );
  }
}
