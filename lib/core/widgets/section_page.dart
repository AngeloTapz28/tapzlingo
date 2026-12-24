import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design/app_colors.dart';
import '../design/tokens.dart';
import 'page_scroll.dart';

/// A page one step below a main section, with a way back to it.
class SectionPage extends StatelessWidget {
  const SectionPage({
    required this.title,
    required this.backLabel,
    required this.backPath,
    required this.children,
    super.key,
  });

  final String title;
  final String backLabel;
  final String backPath;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => PageScroll(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.lg,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextButton.icon(
              onPressed: () => context.go(backPath),
              icon: const Icon(Icons.arrow_back_rounded),
              label: Text(backLabel),
            ),
            Semantics(
              header: true,
              child: Text(title, style: context.text.headlineMedium),
            ),
          ],
        ),
        ...children,
      ],
    ),
  );
}
