import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_page.dart';
import '../../../core/widgets/status_views.dart';
import '../../audio/data/audio_providers.dart';
import '../../audio/presentation/speak_button.dart';
import '../../reminders/data/reminder_providers.dart';
import '../data/drift_learner_repository.dart';
import '../domain/learner.dart';
import 'goal_dialog.dart';
import 'widgets/move_progress_card.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value;
    if (settings == null) return const PageSkeleton();
    final save = ref.read(learnerRepositoryProvider);
    final goal = settings.goal;
    return SectionPage(
      title: 'Settings',
      backLabel: 'Profile',
      backPath: '/profile',
      children: [
        AppCard(
          title: 'Appearance',
          child: SegmentedButton<ThemeChoice>(
            showSelectedIcon: false,
            segments: [
              for (final choice in ThemeChoice.values)
                ButtonSegment(value: choice, label: Text(choice.label)),
            ],
            selected: {settings.theme},
            onSelectionChanged: (choice) => save.setTheme(choice.first),
          ),
        ),
        AppCard(
          title: 'Daily goal',
          action: TextButton(
            onPressed: () => showGoalDialog(context),
            child: const Text('Change'),
          ),
          child: Text(
            '${goal.label}: ${goal.xp} XP. ${goal.description}.',
            style: context.text.bodyLarge,
          ),
        ),
        _RemindersCard(settings: settings),
        _SoundCard(settings: settings),
        AppCard(
          title: 'Language',
          padding: _switchPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Switch(
                title: 'Show romaji with words',
                detail: 'Turn this off to read words in kana only.',
                value: settings.romaji,
                onChanged: save.setRomaji,
              ),
              const _Note('Tapzlingo itself is only in English so far.'),
              const SizedBox(height: Space.md),
            ],
          ),
        ),
        AppCard(
          title: 'Learning',
          padding: _switchPadding,
          child: Column(
            children: [
              _Switch(
                title: 'Play with hearts',
                detail:
                    'Start each lesson with five hearts. A wrong answer costs '
                    'one.',
                value: settings.hearts,
                onChanged: save.setHearts,
              ),
              _Switch(
                title: 'Use absence notes',
                detail: 'A missed day uses a note and keeps your streak.',
                value: settings.streakProtection,
                onChanged: save.setStreakProtection,
              ),
            ],
          ),
        ),
        const MoveProgressCard(),
        AppCard(
          title: 'About',
          child: Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: 'Tapzlingo',
              ),
              icon: const Icon(Icons.description_outlined),
              label: const Text('Licenses'),
            ),
          ),
        ),
      ],
    );
  }
}

/// Switches bring their own space below.
const _switchPadding = EdgeInsets.fromLTRB(20, 20, 20, Space.sm);

class _RemindersCard extends ConsumerWidget {
  const _RemindersCard({required this.settings});

  final AppSettings settings;

  Future<void> _toggle(BuildContext context, WidgetRef ref, bool on) async {
    final messenger = ScaffoldMessenger.of(context);
    final save = ref.read(learnerRepositoryProvider);
    var allowed = true;
    if (on) {
      try {
        allowed = await ref.read(reminderSchedulerProvider).requestPermission();
      } on Object {
        allowed = false;
      }
    }
    if (allowed) return save.setReminders(on);
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'Notifications are blocked. Allow them for Tapzlingo in your '
          'device settings, then try again.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSupported = ref.watch(reminderSchedulerProvider).isSupported;
    final minute = settings.reminderMinute;
    final time = TimeOfDay(hour: minute ~/ 60, minute: minute % 60);
    final failed = ref.watch(reminderSyncProvider).hasError;
    return AppCard(
      title: 'Reminders',
      padding: _switchPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Switch(
            title: 'Remind me to study',
            detail: isSupported
                ? 'Once a day, only if you have not studied yet.'
                : 'Not available on this kind of device.',
            value: isSupported && settings.reminders,
            onChanged: isSupported ? (on) => _toggle(context, ref, on) : null,
          ),
          if (isSupported && settings.reminders) ...[
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Time', style: context.text.titleMedium),
              trailing: Text(
                time.format(context),
                style: context.text.titleMedium?.copyWith(
                  color: context.colors.primary,
                ),
              ),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: time,
                );
                if (picked == null) return;
                await ref
                    .read(learnerRepositoryProvider)
                    .setReminderMinute(picked.hour * 60 + picked.minute);
              },
            ),
            if (failed) ...[
              const _Note('The reminders could not be scheduled.'),
              TextButton(
                onPressed: () => ref.invalidate(reminderSyncProvider),
                child: const Text('Try again'),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _SoundCard extends ConsumerWidget {
  const _SoundCard({required this.settings});

  static const _sample = 'こんにちは';

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final save = ref.read(learnerRepositoryProvider);
    final coverage = ref.watch(speechCoverageProvider).value;
    final canSpeak =
        coverage != null &&
        (coverage.hasDeviceVoice || coverage.recordings.isNotEmpty);
    return AppCard(
      title: 'Sound',
      padding: _switchPadding,
      child: Column(
        children: [
          _Switch(
            title: 'Sound effects',
            detail: 'Short chimes for answers and finished lessons.',
            value: settings.soundEffects,
            onChanged: save.setSoundEffects,
          ),
          Row(
            spacing: Space.sm,
            children: [
              Expanded(
                child: _Switch(
                  title: 'Japanese voice',
                  detail: canSpeak
                      ? 'Turn this off to skip listening questions.'
                      : 'This device has no Japanese voice. You can add one '
                            'in its language or speech settings, then restart '
                            'Tapzlingo.',
                  value: canSpeak && settings.voice,
                  onChanged: canSpeak ? save.setVoice : null,
                ),
              ),
              if (canSpeak && settings.voice)
                const SpeakButton(
                  japanese: _sample,
                  label: 'Hear a sample',
                  canSlow: false,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch({
    required this.title,
    required this.detail,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String detail;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(title, style: context.text.titleMedium),
    subtitle: _Note(detail),
    value: value,
    onChanged: onChanged,
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.text.bodyMedium?.copyWith(color: context.colors.textMuted),
  );
}
