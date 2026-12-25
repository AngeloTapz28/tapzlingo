import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/tokens.dart';
import '../../data/drift_learner_repository.dart';
import '../../domain/learner.dart';
import 'learner_avatar.dart';

Future<void> showEditProfile(BuildContext context, {required String name}) =>
    showDialog<void>(
      context: context,
      builder: (_) => _EditProfileDialog(name: name),
    );

class _EditProfileDialog extends ConsumerStatefulWidget {
  const _EditProfileDialog({required this.name});

  final String name;

  @override
  ConsumerState<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends ConsumerState<_EditProfileDialog> {
  late final _name = TextEditingController(text: widget.name);
  late Avatar _avatar = ref.read(settingsProvider).value?.avatar ?? Avatar.egg;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Enter a name');
      return;
    }
    final navigator = Navigator.of(context);
    final repository = ref.read(learnerRepositoryProvider);
    await repository.rename(name);
    await repository.setAvatar(_avatar);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Edit profile'),
    scrollable: true,
    content: SizedBox(
      width: 320,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            maxLength: LearnerProfile.maxNameLength,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(labelText: 'Name', errorText: _error),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: Space.md),
          AvatarPicker(
            selected: _avatar,
            onSelected: (avatar) => setState(() => _avatar = avatar),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _save, child: const Text('Save')),
    ],
  );
}
