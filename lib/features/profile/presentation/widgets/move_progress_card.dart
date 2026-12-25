import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/utils/clock.dart';
import '../../../../core/utils/local_date.dart';
import '../../../../core/widgets/app_card.dart';
import '../../data/device_progress_picker.dart';
import '../../data/drift_progress_transfer.dart';
import '../../domain/progress_file.dart';

/// Saves progress to a file, and adds it on another device.
class MoveProgressCard extends ConsumerStatefulWidget {
  const MoveProgressCard({super.key});

  @override
  ConsumerState<MoveProgressCard> createState() => _MoveProgressCardState();
}

class _MoveProgressCardState extends ConsumerState<MoveProgressCard> {
  bool _isBusy = false;

  /// Runs one of the two, and says how it went. No message means cancelled.
  Future<void> _run(Future<String?> Function() work) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isBusy = true);
    String? message;
    try {
      message = await work();
    } on NewerProgressException {
      message =
          'This file comes from a newer Tapzlingo. Update the app on this '
          'device first.';
    } on UnreadableProgressException {
      message =
          'This is not a Tapzlingo progress file, or it is damaged. Nothing '
          'was changed.';
    } on Object {
      message = 'That did not work. Your progress here is unchanged.';
    }
    if (mounted) setState(() => _isBusy = false);
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<String?> _save() async {
    final today = LocalDate.from(ref.read(clockProvider)());
    final bytes = await ref.read(progressTransferProvider).export();
    final isSaved = await ref
        .read(progressPickerProvider)
        .save('tapzlingo-progress-$today.json', bytes);
    return isSaved
        ? 'Progress saved. Now load the file on your other device.'
        : null;
  }

  Future<String?> _load() async {
    final bytes = await ref.read(progressPickerProvider).open();
    if (bytes == null || !mounted) return null;
    final transfer = ref.read(progressTransferProvider);
    final file = transfer.read(bytes);
    if (!await _confirm(file.summary)) return null;
    await transfer.add(file);
    return 'Progress added.';
  }

  Future<bool> _confirm(ProgressSummary file) async {
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(file.savedAt);
    final lessons = file.lessons == 1 ? '1 lesson' : '${file.lessons} lessons';
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Add this progress?'),
            content: Text(
              '${file.name}, saved on $date: $lessons and ${file.xp} XP.\n\n'
              'It is added to what this device already has. Nothing here is '
              'lost.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Add'),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) => AppCard(
    title: 'Move progress',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.md,
      children: [
        Text(
          'Save your lessons, XP and streak to a file, then load it in '
          'Tapzlingo on another device. The file is also a good backup.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.textMuted,
          ),
        ),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            FilledButton.icon(
              onPressed: _isBusy ? null : () => _run(_save),
              icon: const Icon(Icons.save_alt_rounded),
              label: const Text('Save to a file'),
            ),
            TextButton.icon(
              onPressed: _isBusy ? null : () => _run(_load),
              icon: const Icon(Icons.file_open_outlined),
              label: const Text('Load from a file'),
            ),
          ],
        ),
      ],
    ),
  );
}
