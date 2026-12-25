import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/core/design/app_colors.dart';
import 'package:tapzlingo/core/design/shape_path.dart';
import 'package:tapzlingo/features/learn/presentation/pictures/word_picture.dart';
import 'package:tapzlingo/features/learn/presentation/places/place.dart';
import 'package:tapzlingo/features/learn/presentation/places/place_painter.dart';

void main() {
  test('shapes are read like the paths of an SVG file', () {
    Rect bounds(String shape) => shapePath(shape).getBounds();
    expect(bounds('M1 2H11V7H1Z'), const Rect.fromLTRB(1, 2, 11, 7));
    // Small letters count from the last point; numbers may touch.
    expect(bounds('m1 2h10v5h-10z'), const Rect.fromLTRB(1, 2, 11, 7));
    expect(bounds('M0 0 10 0 10-5.5Z'), const Rect.fromLTRB(0, -5.5, 10, 0));
    // Closing goes back to where the shape began.
    expect(bounds('M5 5h4v4zl-5-5'), const Rect.fromLTRB(0, 0, 9, 9));
    // T goes on in the direction that Q arrived in.
    final wave = shapePath('M0 0Q5-10 10 0T20 0').getBounds();
    expect(wave.top, lessThan(0));
    expect(wave.bottom, greaterThan(0));
    final circle = shapePath('M0 5a5 5 0 1 0 10 0a5 5 0 1 0-10 0Z');
    expect(circle.contains(const Offset(5, 1)), isTrue);
    expect(circle.contains(const Offset(1, 1)), isFalse);
    expect(() => shapePath('M0 0S1 1 2 2'), throwsFormatException);
  });

  test('neighbouring units never look the same', () {
    final file = File('assets/content/curriculum.json').readAsStringSync();
    final units = (jsonDecode(file) as Map)['units'] as List;
    for (var i = 1; i < units.length; i++) {
      final [before, unit] = [units[i - 1] as Map, units[i] as Map];
      if (before['stage'] != unit['stage']) continue;
      expect(
        sceneryOf(unit['id'] as String, i + 1).place,
        isNot(sceneryOf(before['id'] as String, i).place),
        reason: '${unit['id']}',
      );
    }
  });

  test('text is readable on every backdrop', () {
    for (final (colors, isNight) in const [
      (AppColors.light, false),
      (AppColors.dark, true),
    ]) {
      final text = colors.textMuted.computeLuminance() + 0.05;
      for (final place in Place.values) {
        for (final isAutumn in [false, true]) {
          final painter = BackdropPainter(
            scenery: (place: place, isAutumn: isAutumn),
            isNight: isNight,
            paper: colors.background,
          );
          for (final ground in painter.grounds) {
            final behind = ground.computeLuminance() + 0.05;
            final contrast = text > behind ? text / behind : behind / text;
            expect(
              contrast,
              greaterThan(4.5),
              reason: '$place, autumn: $isAutumn, night: $isNight, $ground',
            );
          }
        }
      }
    }
  });

  test('every drawing belongs to a word', () {
    final file = File('assets/content/vocabulary.json').readAsStringSync();
    final words = {
      for (final word in (jsonDecode(file) as Map)['words'] as List)
        (word as Map)['id'],
    };
    expect(words, containsAll(drawnWords));
    expect(hasPicture('neko'), isTrue);
    expect(hasPicture('ashita'), isFalse);
    expect(hasPicture(null), isFalse);
  });

  test('white characters are readable on every accent', () {
    for (final place in Place.values) {
      final contrast = 1.05 / (place.accent.computeLuminance() + 0.05);
      // Large text needs 3 to 1.
      expect(contrast, greaterThan(3), reason: place.name);
    }
  });
}
