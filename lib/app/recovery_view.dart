import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/database/app_database.dart';
import '../core/database/database_files.dart';
import '../core/design/tokens.dart';
import '../core/utils/clock.dart';
import '../core/widgets/status_views.dart';
import 'bootstrap.dart';

final _backupTimeProvider = FutureProvider.autoDispose<DateTime?>(
  (ref) async => ref.watch(databaseFilesProvider)?.backupTime(),
);

/// Shown when saved data cannot be opened. Offers a way forward without ever
/// deleting anything.
class RecoveryView extends ConsumerStatefulWidget {
  const RecoveryView({required this.error, super.key});

  final Object error;

  @override
  ConsumerState<RecoveryView> createState() => _RecoveryViewState();
}

class _RecoveryViewState extends ConsumerState<RecoveryView> {
  bool _isBusy = false;

  bool get _isNewer => widget.error is NewerDatabaseException;

  Future<bool> _confirm(String title, String message, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ) ??
      false;

  /// Closes the database, changes its files, then starts the app again.
  Future<void> _repair(
    Future<void> Function(DatabaseFiles files, DateTime now) change,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isBusy = true);
    try {
      try {
        await ref.read(databaseProvider).close();
      } on Object {
        // It never opened, so there is nothing to close.
      }
      await change(ref.read(databaseFilesProvider)!, ref.read(clockProvider)());
    } on Object {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'That did not work. Close any other Tapzlingo window and try '
            'again.',
          ),
        ),
      );
    }
    ref
      ..invalidate(databaseProvider)
      ..invalidate(bootstrapProvider);
    if (mounted) setState(() => _isBusy = false);
  }

  Future<void> _restore(String date) async {
    final isSure = await _confirm(
      'Restore your backup?',
      'Tapzlingo goes back to how it was on $date. Anything after that is '
          'missing from the backup.',
      'Restore',
    );
    if (isSure) await _repair((files, now) => files.restoreBackup(now));
  }

  Future<void> _startFresh() async {
    final isSure = await _confirm(
      'Start from the beginning?',
      'Your lessons, XP and streak start again at zero. The old data stays on '
          'this device, but Tapzlingo will no longer use it.',
      'Start fresh',
    );
    if (isSure) await _repair((files, now) => files.startFresh(now));
  }

  @override
  Widget build(BuildContext context) {
    void retry() => ref.invalidate(bootstrapProvider);
    if (_isNewer) {
      return MessageView(
        title: 'Please update Tapzlingo',
        message:
            'Your progress was saved by a newer version. It is safe, and '
            'will open once this device has the newest version.',
        actionLabel: 'Try again',
        onAction: retry,
      );
    }
    final canRepair = ref.watch(databaseFilesProvider) != null;
    final backup = ref.watch(_backupTimeProvider).value;
    final date = backup == null
        ? null
        : MaterialLocalizations.of(context).formatMediumDate(backup);
    return Column(
      children: [
        Expanded(
          child: MessageView(
            title: 'Tapzlingo could not start',
            message:
                'Your saved data could not be opened. Close any other '
                'Tapzlingo window, then try again.',
            actionLabel: 'Try again',
            onAction: _isBusy ? null : retry,
          ),
        ),
        if (canRepair)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: Space.md,
                children: [
                  if (date != null)
                    TextButton(
                      onPressed: _isBusy ? null : () => _restore(date),
                      child: Text('Restore backup from $date'),
                    ),
                  TextButton(
                    onPressed: _isBusy ? null : _startFresh,
                    child: const Text('Start fresh'),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
