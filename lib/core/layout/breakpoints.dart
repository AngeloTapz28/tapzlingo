import 'package:flutter/widgets.dart';

enum ScreenSize {
  compact,
  medium,
  expanded;

  static ScreenSize of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 600) return compact;
    if (width < 1024) return medium;
    return expanded;
  }
}
