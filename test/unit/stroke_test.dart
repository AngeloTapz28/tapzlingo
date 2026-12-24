import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tapzlingo/features/writing/domain/stroke.dart';

/// Judges drawings of every stroke of every character that can be written.
void main() {
  final json = jsonDecode(
    File('assets/content/strokes.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final book = {
    for (final MapEntry(:key, :value)
        in (json['strokes'] as Map<String, dynamic>).entries)
      key: [
        for (final text in (value as List).cast<String>()) Stroke.parse(text),
      ],
  };

  /// The same stroke, shifted, resized and shaken as a finger would.
  Stroke wobbly(Stroke stroke, Random random) {
    double shake(double most) => (random.nextDouble() * 2 - 1) * most;
    final (dx, dy) = (shake(60), shake(60));
    final scale = 1 + shake(0.12);
    final centre = stroke.points[stroke.points.length ~/ 2];
    return Stroke([
      for (final point in stroke.points)
        (
          x: centre.x + (point.x - centre.x) * scale + dx + shake(14),
          y: centre.y + (point.y - centre.y) * scale + dy + shake(14),
        ),
    ]);
  }

  test('a normal, imperfect drawing is accepted', () {
    final random = Random(5);
    var drawn = 0;
    var refused = 0;
    book.forEach((character, strokes) {
      for (final stroke in strokes) {
        for (var i = 0; i < 20; i++) {
          drawn++;
          if (!stroke.matches(wobbly(stroke, random))) refused++;
        }
      }
    });
    printOnFailure('$refused of $drawn refused');
    expect(refused / drawn, lessThan(0.01));
  });

  test('no stroke is ever impossible to draw', () {
    final random = Random(9);
    book.forEach((character, strokes) {
      for (final (index, stroke) in strokes.indexed) {
        final accepted = [
          for (var i = 0; i < 20; i++) stroke.matches(wobbly(stroke, random)),
        ].where((isRight) => isRight);
        expect(
          accepted.length,
          greaterThan(15),
          reason: '$character, stroke ${index + 1}',
        );
      }
    });
  });

  test('a circle may start anywhere and go either way', () {
    var circles = 0;
    book.forEach((character, strokes) {
      for (final stroke in strokes.where((stroke) => stroke.isCircle)) {
        circles++;
        final ring = stroke.points.sublist(1);
        for (var from = 0; from < ring.length; from++) {
          final turned = [...ring.skip(from), ...ring.take(from), ring[from]];
          expect(stroke.matches(Stroke(turned)), isTrue);
          expect(stroke.matches(Stroke(turned.reversed.toList())), isTrue);
        }
        // Half a circle is not one, nor is a circle somewhere else.
        expect(
          stroke.matches(Stroke(ring.sublist(0, ring.length ~/ 2))),
          isFalse,
        );
        expect(
          stroke.matches(
            Stroke([for (final p in stroke.points) (x: p.x - 400, y: p.y)]),
          ),
          isFalse,
        );
      }
    });
    expect(circles, 10);
  });

  test('a stroke drawn backwards is refused', () {
    book.forEach((character, strokes) {
      for (final (index, stroke) in strokes.indexed) {
        // Dots have no direction worth judging.
        if (stroke.length < Stroke.size * 0.25 || stroke.isCircle) continue;
        final backwards = Stroke(stroke.points.reversed.toList());
        expect(
          stroke.matches(backwards),
          isFalse,
          reason: '$character, stroke ${index + 1}',
        );
      }
    });
  });

  test('strokes out of order are nearly always refused', () {
    var tried = 0;
    final accepted = <String>[];
    book.forEach((character, strokes) {
      for (var expected = 0; expected < strokes.length; expected++) {
        for (var drawn = 0; drawn < strokes.length; drawn++) {
          if (drawn == expected) continue;
          tried++;
          if (strokes[expected].matches(strokes[drawn])) {
            accepted.add('$character ${expected + 1}<${drawn + 1}');
          }
        }
      }
    });
    // Close parallel strokes and dots, as in 書 and 語, cannot be told apart
    // while still forgiving a shaky hand.
    expect(
      accepted.length / tried,
      lessThan(0.06),
      reason: '${accepted.length} of $tried: $accepted',
    );
  });

  test('scribbles and taps are refused for real strokes', () {
    final one = book['一']!.single;
    expect(one.matches(const Stroke([])), isFalse);
    expect(one.matches(const Stroke([(x: 110, y: 543)])), isFalse);
    expect(
      one.matches(
        Stroke([
          for (var i = 0; i < 5; i++) ...[
            (x: 110.0, y: 543.0),
            (x: 969.0, y: 500.0),
          ],
        ]),
      ),
      isFalse,
    );
  });
}
