import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/local_date.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_page.dart';
import '../../../core/widgets/status_views.dart';
import '../../profile/data/drift_learner_repository.dart';
import '../../profile/domain/learner.dart';
import '../data/drift_attendance_repository.dart';
import '../domain/attendance.dart';
import 'widgets/day_stamp.dart';

class AttendancePage extends ConsumerWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(attendanceProvider)) {
        AsyncValue(:final value?) => _AttendanceView(
          attendance: value,
          today: ref.watch(todayProvider),
          settings: ref.watch(settingsProvider).value ?? const AppSettings(),
          onProtection: ref.read(learnerRepositoryProvider).setStreakProtection,
        ),
        AsyncError() => MessageView(
          title: 'Your attendance card could not be loaded',
          message: 'Your stamps are safe. Try loading it again.',
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(attendanceProvider),
        ),
        _ => const PageSkeleton(),
      };
}

class _AttendanceView extends StatelessWidget {
  const _AttendanceView({
    required this.attendance,
    required this.today,
    required this.settings,
    required this.onProtection,
  });

  final Attendance attendance;
  final LocalDate today;
  final AppSettings settings;
  final ValueChanged<bool> onProtection;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.textMuted,
    );
    final notes = attendance.notes;
    return SectionPage(
      title: 'Attendance card',
      backLabel: 'Home',
      backPath: '/home',
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.md,
            children: [
              _Figure(attendance.streakOn(today).length, 'Day streak'),
              _Figure(attendance.longestStreak, 'Longest streak'),
              _Figure(attendance.lessonDays.length, 'Days studied'),
            ],
          ),
        ),
        _Calendar(attendance: attendance, today: today),
        AppCard(
          title: 'Absence notes',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                spacing: Space.sm,
                children: [
                  for (var i = 0; i < Attendance.maxNotes; i++)
                    ExcludeSemantics(
                      child: DayStamp(
                        mark: i < notes ? DayMark.excused : DayMark.none,
                        size: 40,
                      ),
                    ),
                  Expanded(
                    child: Text(
                      notes == 1 ? '1 note left' : '$notes notes left',
                      style: context.text.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.md),
              Text(
                'If you miss a day, a note is used automatically and your '
                'streak goes on. You earn a note for every '
                '${Attendance.daysPerNote} days of a streak, and can keep '
                '${Attendance.maxNotes}.',
                style: muted,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Use absence notes',
                  style: context.text.titleMedium,
                ),
                value: settings.streakProtection,
                onChanged: onProtection,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.value, this.label);

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: MergeSemantics(
      child: AppCard(
        padding: const EdgeInsets.all(Space.md),
        child: Column(
          children: [
            Text('$value', style: context.text.headlineMedium),
            Text(
              label,
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.textMuted,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Calendar extends StatefulWidget {
  const _Calendar({required this.attendance, required this.today});

  final Attendance attendance;
  final LocalDate today;

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July', //
    'August', 'September', 'October', 'November', 'December',
  ];
  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  /// The first day of the month on show.
  late LocalDate _month = _startOfMonth(widget.today);

  static LocalDate _startOfMonth(LocalDate day) =>
      LocalDate(day.year, day.month, 1);

  DayMark _mark(LocalDate day) => widget.attendance.lessonDays.contains(day)
      ? DayMark.stamped
      : widget.attendance.excusedDays.contains(day)
      ? DayMark.excused
      : DayMark.none;

  void _show(LocalDate dayInMonth) =>
      setState(() => _month = _startOfMonth(dayInMonth));

  @override
  Widget build(BuildContext context) {
    final first = _startOfMonth(widget.attendance.firstDay ?? widget.today);
    final hasEarlier = first.compareTo(_month) < 0;
    final hasLater = _month.compareTo(_startOfMonth(widget.today)) < 0;
    final blanks = _month.weekday - 1;
    final cells = blanks + _month.daysInMonth;
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Earlier month',
                onPressed: hasEarlier ? () => _show(_month.addDays(-1)) : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  '${_months[_month.month - 1]} ${_month.year}',
                  textAlign: TextAlign.center,
                  style: context.text.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Later month',
                onPressed: hasLater ? () => _show(_month.addDays(31)) : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: Space.sm),
          ExcludeSemantics(
            child: Row(
              children: [
                for (final letter in _letters)
                  Expanded(
                    child: Text(
                      letter,
                      textAlign: TextAlign.center,
                      style: context.text.labelMedium?.copyWith(
                        color: context.colors.textMuted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          for (var start = 0; start < cells; start += 7)
            Row(
              children: [
                for (var cell = start; cell < start + 7; cell++)
                  Expanded(
                    child: cell < blanks || cell >= cells
                        ? const SizedBox.shrink()
                        : _day(_month.addDays(cell - blanks)),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _day(LocalDate day) {
    final mark = _mark(day);
    return Semantics(
      label:
          '${day.day} ${_months[day.month - 1]}'
          '${day == widget.today ? ', today' : ''}'
          '${switch (mark) {
            DayMark.stamped => ', studied',
            DayMark.excused => ', excused',
            DayMark.none => '',
          }}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Center(
          child: DayStamp(
            mark: mark,
            size: 36,
            isToday: day == widget.today,
            number: day.day,
          ),
        ),
      ),
    );
  }
}
