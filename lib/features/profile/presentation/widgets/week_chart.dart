import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/utils/local_date.dart';

/// XP for each day of a week. Pointing at, tapping or tabbing to a day shows
/// its value above the chart.
class WeekChart extends StatefulWidget {
  const WeekChart({
    required this.monday,
    required this.today,
    required this.xp,
    required this.goal,
    super.key,
  });

  final LocalDate monday;
  final LocalDate today;

  /// Days without XP may be missing.
  final Map<LocalDate, int> xp;
  final int goal;

  @override
  State<WeekChart> createState() => _WeekChartState();
}

class _WeekChartState extends State<WeekChart> {
  static const _names = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', //
    'Saturday', 'Sunday',
  ];
  static const _plotHeight = 132.0;

  int? _picked;

  @override
  void didUpdateWidget(WeekChart old) {
    super.didUpdateWidget(old);
    if (old.monday != widget.monday) _picked = null;
  }

  int _xpOn(int day) => widget.xp[widget.monday.addDays(day)] ?? 0;

  /// Today to begin with, or the best day of an earlier week.
  int get _shown {
    if (_picked case final day?) return day;
    final today = widget.today.dayNumber - widget.monday.dayNumber;
    if (today < 7) return today;
    var best = 0;
    for (var day = 1; day < 7; day++) {
      if (_xpOn(day) > _xpOn(best)) best = day;
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final shown = _shown;
    // Room above the goal line even in a week without XP.
    final top = [
      widget.goal * 1.25,
      for (var day = 0; day < 7; day++) _xpOn(day).toDouble(),
    ].reduce(max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(
            '${_names[shown]}: ${_xpOn(shown)} XP',
            style: context.text.titleMedium,
          ),
        ),
        const SizedBox(height: Space.md),
        Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: _plotHeight * (1 - widget.goal / top),
              child: CustomPaint(
                size: const Size(double.infinity, 1),
                painter: _DashedLine(colors.textMuted),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var day = 0; day < 7; day++)
                  Expanded(child: _day(context, day, top, day == shown)),
              ],
            ),
          ],
        ),
        const SizedBox(height: Space.sm),
        Text(
          'Dashed line: your goal of ${widget.goal} XP a day',
          style: context.text.bodySmall?.copyWith(color: colors.textMuted),
        ),
      ],
    );
  }

  Widget _day(BuildContext context, int day, double top, bool isShown) {
    final colors = context.colors;
    final xp = _xpOn(day);
    void pick(bool active) {
      if (active) setState(() => _picked = day);
    }

    return Semantics(
      label: '${_names[day]}, $xp XP',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Corner.control),
        onTap: () => pick(true),
        onHover: pick,
        onFocusChange: pick,
        child: Column(
          children: [
            Container(
              height: _plotHeight,
              alignment: Alignment.bottomCenter,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: colors.line, width: 2),
                ),
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: xp / top),
                duration: context.motion(Motion.reward),
                curve: Motion.curve,
                builder: (_, share, _) => Container(
                  width: 24,
                  height: (_plotHeight - 2) * share,
                  decoration: BoxDecoration(
                    color: colors.chart,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: Space.xs),
            Container(
              constraints: const BoxConstraints(minWidth: 28),
              padding: const EdgeInsets.symmetric(vertical: 2),
              decoration: BoxDecoration(
                color: isShown ? colors.yolkSoft : null,
                borderRadius: BorderRadius.circular(Corner.control),
              ),
              child: Text(
                _names[day][0],
                textAlign: TextAlign.center,
                style: context.text.labelMedium?.copyWith(
                  color: isShown ? colors.text : colors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedLine extends CustomPainter {
  const _DashedLine(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, 0), Offset(min(x + 4, size.width), 0), pen);
    }
  }

  @override
  bool shouldRepaint(_DashedLine old) => old.color != color;
}
