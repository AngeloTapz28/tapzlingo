import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tapzlingo/features/learn/presentation/places/place.dart';
import 'package:tapzlingo/features/learn/presentation/places/place_painter.dart';

/// Every place in both seasons, by day and by night, a little into its
/// movement. Look at the picture after changing a drawing.
void main() {
  for (final isNight in [false, true]) {
    final name = isNight ? 'places_night' : 'places_day';
    testWidgets(name, (tester) async {
      tester.view.physicalSize = const Size(6 * 260, 2 * 420);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            children: [
              for (final isAutumn in [false, true])
                for (final place in Place.values)
                  CustomPaint(
                    size: const Size(260, 420),
                    painter: PlacePainter(
                      scenery: (place: place, isAutumn: isAutumn),
                      isNight: isNight,
                      rows: 2,
                      rowHeight: 90,
                    ),
                    foregroundPainter: PlaceMotionPainter(
                      scenery: (place: place, isAutumn: isAutumn),
                      isNight: isNight,
                      time: const AlwaysStoppedAnimation(0.075),
                    ),
                  ),
            ],
          ),
        ),
      );
      await expectLater(
        find.byType(Wrap),
        matchesGoldenFile('images/$name.png'),
      );
    });
  }
}
