import 'dart:ui';

/// Where a unit takes the learner. Each place is drawn by the app itself.
enum Place {
  school(Color(0xFFD94A75)),
  seaside(Color(0xFF1B809D)),
  festival(Color(0xFF7A55C7)),
  fuji(Color(0xFF3476C2)),
  temple(Color(0xFF2A8450)),
  village(Color(0xFFC25530));

  const Place(this.accent);

  /// The colour of finished lessons here. White is readable on it.
  final Color accent;
}

/// A place in one of its two seasons, so that a second visit looks different.
typedef Scenery = ({Place place, bool isAutumn});

/// Units without an entry go around the places by their number.
const _sceneries = <String, Scenery>{
  'words-greetings': (place: Place.school, isAutumn: false),
  'words-numbers': (place: Place.festival, isAutumn: false),
  'words-calendar': (place: Place.temple, isAutumn: true),
  'words-family': (place: Place.village, isAutumn: false),
  'words-food': (place: Place.festival, isAutumn: true),
  'words-animals': (place: Place.temple, isAutumn: false),
  'words-colors': (place: Place.fuji, isAutumn: true),
  'words-places': (place: Place.school, isAutumn: true),
  'words-transport': (place: Place.seaside, isAutumn: false),
  'words-objects': (place: Place.village, isAutumn: true),
  'words-time': (place: Place.seaside, isAutumn: true),
  'words-weather': (place: Place.fuji, isAutumn: false),
  'words-body': (place: Place.temple, isAutumn: true),
  'words-routine': (place: Place.school, isAutumn: false),
};

/// [number] is the unit's place in the whole course, starting at 1.
Scenery sceneryOf(String unitId, int number) {
  final round = number - 1;
  return _sceneries[unitId] ??
      (
        place: Place.values[round % Place.values.length],
        isAutumn: (round ~/ Place.values.length).isOdd,
      );
}
