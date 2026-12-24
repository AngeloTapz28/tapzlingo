import 'package:flutter/animation.dart';

abstract final class Space {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const huge = 48.0;
}

abstract final class Corner {
  static const control = 12.0;
  static const card = 20.0;
  static const hero = 28.0;
}

abstract final class Motion {
  static const press = Duration(milliseconds: 120);
  static const transition = Duration(milliseconds: 240);
  static const reward = Duration(milliseconds: 600);
  static const curve = Curves.easeOutCubic;
}
