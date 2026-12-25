@Tags(['screens'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/core/design/app_theme.dart';
import 'package:tapzlingo/core/widgets/teacher.dart';

void main() {
  testWidgets('teacher', (tester) async {
    tester.view
      ..physicalSize = const Size(1040, 520)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Material(
          child: Wrap(
            children: [
              for (final mood in Mood.values)
                Padding(
                  padding: const EdgeInsets.all(5),
                  child: Teacher(width: 120, mood: mood),
                ),
              for (final prop in Prop.values)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Teacher(width: 140, mood: Mood.wink, prop: prop),
                ),
            ],
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => precacheImage(
        Teacher.picture,
        tester.element(find.byType(Teacher).first),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('images/teacher.png'),
    );
  });
}
