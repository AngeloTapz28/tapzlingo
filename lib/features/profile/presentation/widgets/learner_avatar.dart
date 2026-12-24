import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design/app_colors.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/widgets/brand.dart';
import '../../data/drift_learner_repository.dart';
import '../../domain/learner.dart';

class AvatarPicture extends StatelessWidget {
  const AvatarPicture({required this.avatar, required this.size, super.key});

  final Avatar avatar;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (icon, fill) = switch (avatar) {
      Avatar.egg => (null, null),
      Avatar.cat => (Icons.pets_rounded, colors.yolk),
      Avatar.flower => (Icons.local_florist_rounded, colors.accent),
      Avatar.star => (Icons.star_rounded, colors.yolk),
      Avatar.rocket => (Icons.rocket_launch_rounded, colors.accent),
      Avatar.music => (Icons.music_note_rounded, colors.yolk),
    };
    if (icon == null) return MascotFace(size: size);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(icon, size: size * 0.55, color: AppColors.onWarm),
    );
  }
}

/// The picture the learner has chosen.
class LearnerAvatar extends ConsumerWidget {
  const LearnerAvatar({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ExcludeSemantics(
    child: AvatarPicture(
      avatar: ref.watch(settingsProvider).value?.avatar ?? Avatar.egg,
      size: size,
    ),
  );
}

class AvatarPicker extends StatelessWidget {
  const AvatarPicker({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final Avatar selected;
  final ValueChanged<Avatar> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Space.sm,
    runSpacing: Space.sm,
    children: [
      for (final avatar in Avatar.values)
        Semantics(
          button: true,
          selected: avatar == selected,
          label: avatar.label,
          child: Material(
            color: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Corner.card),
              side: BorderSide(
                width: 3,
                color: avatar == selected
                    ? context.colors.primary
                    : Colors.transparent,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onSelected(avatar),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: AvatarPicture(avatar: avatar, size: 52),
              ),
            ),
          ),
        ),
    ],
  );
}
