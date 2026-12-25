import 'package:material_ui/material_ui.dart';

/// Tapzlingo's named colours. Widgets use these, never raw hex values.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.muted,
    required this.line,
    required this.text,
    required this.textMuted,
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.yolk,
    required this.yolkSoft,
    required this.accent,
    required this.accentSoft,
    required this.heroStart,
    required this.heroEnd,
    required this.shadow,
    required this.chart,
    required this.ink,
    required this.right,
    required this.wrong,
  });

  static const light = AppColors(
    background: Color(0xFFFBF8F1),
    surface: Color(0xFFFFFFFF),
    muted: Color(0xFFF1EDE2),
    line: Color(0xFFE6E0D2),
    text: Color(0xFF2A2E2B),
    textMuted: Color(0xFF5F675F),
    primary: Color(0xFF1B7F45),
    onPrimary: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFDDF1E3),
    yolk: Color(0xFFFFD66B),
    yolkSoft: Color(0xFFFFF1CC),
    accent: Color(0xFFF08A3C),
    accentSoft: Color(0xFFFFE6D2),
    heroStart: Color(0xFF1B7F45),
    heroEnd: Color(0xFF12633A),
    shadow: Color(0x143A3320),
    chart: Color(0xFF1B7F45),
    ink: Color(0xFF26332B),
    right: Color(0xFFA7E8BD),
    wrong: Color(0xFFFFC39B),
  );

  static const dark = AppColors(
    background: Color(0xFF141A16),
    surface: Color(0xFF1E2620),
    muted: Color(0xFF2A342D),
    line: Color(0xFF344038),
    text: Color(0xFFEEF2EC),
    textMuted: Color(0xFFA9B5AB),
    primary: Color(0xFF5CCB86),
    onPrimary: Color(0xFF0E2316),
    primarySoft: Color(0xFF21402C),
    yolk: Color(0xFFF2C755),
    yolkSoft: Color(0xFF423817),
    accent: Color(0xFFFFA45C),
    accentSoft: Color(0xFF47301C),
    heroStart: Color(0xFF1F6B41),
    heroEnd: Color(0xFF164C30),
    shadow: Color(0x00000000),
    chart: Color(0xFF3DAA69),
    ink: Color(0xFF0A0F0C),
    right: Color(0xFF2A6B42),
    wrong: Color(0xFF7A4420),
  );

  /// Text on yolk and orange, in both themes: white is unreadable there.
  /// The pen a teacher marks good work with.
  static const redPen = Color(0xFFE2473F);

  static const onWarm = Color(0xFF2A2E2B);

  /// Text on the hero card, which stays dark green in both themes.
  static const onHero = Color(0xFFFFFFFF);

  final Color background;
  final Color surface;
  final Color muted;
  final Color line;
  final Color text;
  final Color textMuted;
  final Color primary;
  final Color onPrimary;
  final Color primarySoft;
  final Color yolk;
  final Color yolkSoft;
  final Color accent;
  final Color accentSoft;
  final Color heroStart;
  final Color heroEnd;
  final Color shadow;

  /// Bars in charts: like [primary], but less bright on dark cards.
  final Color chart;

  /// The pen line around buttons and cards, as in a comic.
  final Color ink;

  /// Answers that were right or wrong.
  final Color right;
  final Color wrong;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      muted: mix(muted, other.muted),
      line: mix(line, other.line),
      text: mix(text, other.text),
      textMuted: mix(textMuted, other.textMuted),
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      primarySoft: mix(primarySoft, other.primarySoft),
      yolk: mix(yolk, other.yolk),
      yolkSoft: mix(yolkSoft, other.yolkSoft),
      accent: mix(accent, other.accent),
      accentSoft: mix(accentSoft, other.accentSoft),
      heroStart: mix(heroStart, other.heroStart),
      heroEnd: mix(heroEnd, other.heroEnd),
      shadow: mix(shadow, other.shadow),
      chart: mix(chart, other.chart),
      ink: mix(ink, other.ink),
      right: mix(right, other.right),
      wrong: mix(wrong, other.wrong),
    );
  }
}

extension DesignContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;

  /// Zero when the system asks for reduced motion.
  Duration motion(Duration duration) =>
      MediaQuery.disableAnimationsOf(this) ? Duration.zero : duration;
}
