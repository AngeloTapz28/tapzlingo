import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'comic_shape.dart';
import 'tokens.dart';

abstract final class AppType {
  static const latin = 'Nunito';
  static const japaneseFamily = 'MPLUSRounded1c';

  static TextStyle style(
    double size,
    FontWeight weight, {
    double height = 1.4,
  }) => TextStyle(
    fontFamily: latin,
    fontFamilyFallback: const [japaneseFamily],
    fontSize: size,
    height: height,
    fontWeight: weight,
    // Nunito is one variable file, so its weight axis is set directly.
    fontVariations: [FontVariation('wght', weight.value.toDouble())],
  );

  /// Japanese text. The locale matters: without it some systems draw the
  /// Chinese shape of a shared character.
  static TextStyle japanese(double size, {Color? color}) => TextStyle(
    fontFamily: japaneseFamily,
    fontSize: size,
    height: 1.2,
    fontWeight: FontWeight.w700,
    color: color,
    locale: const Locale('ja'),
  );
}

abstract final class AppTheme {
  static final light = _build(AppColors.light, Brightness.light);
  static final dark = _build(AppColors.dark, Brightness.dark);

  static const _depth = 5.0;

  static double _sink(Set<WidgetState> states) =>
      states.contains(WidgetState.pressed) ? _depth : 0;

  static ThemeData _build(AppColors c, Brightness brightness) {
    final text = TextTheme(
      headlineMedium: AppType.style(28, FontWeight.w800, height: 1.2),
      headlineSmall: AppType.style(24, FontWeight.w800, height: 1.25),
      titleLarge: AppType.style(20, FontWeight.w800, height: 1.3),
      titleMedium: AppType.style(16, FontWeight.w700),
      titleSmall: AppType.style(14, FontWeight.w700),
      bodyLarge: AppType.style(16, FontWeight.w500),
      bodyMedium: AppType.style(15, FontWeight.w500),
      bodySmall: AppType.style(13, FontWeight.w600),
      labelLarge: AppType.style(16, FontWeight.w800),
      labelMedium: AppType.style(13, FontWeight.w700),
      labelSmall: AppType.style(12, FontWeight.w700),
    ).apply(bodyColor: c.text, displayColor: c.text);

    final scheme =
        ColorScheme.fromSeed(
          seedColor: c.primary,
          brightness: brightness,
        ).copyWith(
          primary: c.primary,
          onPrimary: c.onPrimary,
          primaryContainer: c.primarySoft,
          onPrimaryContainer: c.text,
          secondary: c.yolk,
          onSecondary: AppColors.onWarm,
          secondaryContainer: c.primarySoft,
          onSecondaryContainer: c.text,
          tertiary: c.accent,
          onTertiary: AppColors.onWarm,
          surface: c.surface,
          onSurface: c.text,
          onSurfaceVariant: c.textMuted,
          outline: c.line,
          outlineVariant: c.line,
        );

    const buttonShape = StadiumBorder();
    const buttonPadding = EdgeInsets.symmetric(
      horizontal: Space.xl,
      vertical: Space.md,
    );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      fontFamily: AppType.latin,
      fontFamilyFallback: const [AppType.japaneseFamily],
      textTheme: text,
      extensions: [c],
      focusColor: c.accent.withValues(alpha: 0.22),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? c.onPrimary : c.textMuted,
        ),
        trackOutlineColor: WidgetStatePropertyAll(c.textMuted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style:
            FilledButton.styleFrom(
              minimumSize: const Size(48, 52),
              padding: buttonPadding,
              textStyle: text.labelLarge,
            ).copyWith(
              shape: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.disabled)
                    ? ComicShape(side: BorderSide(color: c.line, width: 2.5))
                    : ComicShape(
                        side: BorderSide(color: c.ink, width: 2.5),
                        depth: _depth,
                        sink: _sink(states),
                      ),
              ),
              // The label goes down with the button.
              foregroundBuilder: (_, states, child) => Transform.translate(
                offset: Offset(0, _sink(states)),
                child: child,
              ),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: text.titleSmall,
          shape: buttonShape,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: text.titleSmall,
          backgroundColor: c.surface,
          side: BorderSide(color: c.ink, width: 2),
          selectedBackgroundColor: c.primarySoft,
          selectedForegroundColor: c.text,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.titleLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Corner.hero),
          side: BorderSide(color: c.ink, width: 2.5),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Corner.control),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(Corner.control),
          borderSide: BorderSide(color: c.ink, width: 2),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.primarySoft,
        height: 72,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? c.primary
                : c.textMuted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelSmall!.copyWith(
            color: states.contains(WidgetState.selected) ? c.text : c.textMuted,
          ),
        ),
      ),
    );
  }
}
