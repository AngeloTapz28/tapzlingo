@Tags(['screens'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/core/design/app_theme.dart';
import 'package:tapzlingo/features/learn/presentation/pictures/word_picture.dart';

void main() {
  testWidgets('word pictures', (tester) async {
    tester.view
      ..physicalSize = const Size(1320, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Material(
          child: Wrap(
            children: [
              for (final word in drawnWords)
                Padding(
                  padding: const EdgeInsets.all(5),
                  child: WordPicture(word, size: 100),
                ),
            ],
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('images/word_pictures.png'),
    );
  });
}
