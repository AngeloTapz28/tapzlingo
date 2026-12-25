import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/app_theme.dart';
import '../../domain/course.dart';

/// Icon names used in the curriculum file.
const lessonIcons = <String, IconData>{
  'greetings': Icons.waving_hand_rounded,
  'numbers': Icons.pin_rounded,
  'calendar': Icons.calendar_month_rounded,
  'family': Icons.family_restroom_rounded,
  'food': Icons.restaurant_rounded,
  'animals': Icons.pets_rounded,
  'colors': Icons.palette_rounded,
  'places': Icons.place_rounded,
  'transport': Icons.train_rounded,
  'objects': Icons.backpack_rounded,
  'time': Icons.schedule_rounded,
  'weather': Icons.wb_sunny_rounded,
  'health': Icons.healing_rounded,
  'routine': Icons.alarm_rounded,
  'talk': Icons.forum_rounded,
  'travel': Icons.directions_walk_rounded,
  'shop': Icons.shopping_bag_rounded,
};

/// The first character of a character lesson, the mark or small word a sound
/// or grammar lesson is about, or a picture for word lessons.
/// Decorative: the lesson title is always shown or announced beside it.
class LessonSymbol extends StatelessWidget {
  const LessonSymbol({
    required this.lesson,
    required this.size,
    this.color,
    super.key,
  });

  final Lesson lesson;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? context.colors.text;
    final text =
        lesson.grammar?.symbol ??
        lesson.sound?.symbol ??
        lesson.kanji.firstOrNull?.character ??
        lesson.kana.firstOrNull?.character;
    return ExcludeSemantics(
      child: text == null
          ? Icon(
              lessonIcons[lesson.icon] ?? Icons.menu_book_rounded,
              size: size,
              color: ink,
            )
          : Text(
              text,
              textScaler: TextScaler.noScaling,
              // Longer ones, such as きゃ or でした, have to fit where one
              // character does.
              style: AppType.japanese(switch (text.length) {
                1 => size,
                2 => size * 0.7,
                _ => size * 0.5,
              }, color: ink),
            ),
    );
  }
}
