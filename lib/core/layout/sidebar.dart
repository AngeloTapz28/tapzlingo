import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/profile/data/drift_learner_repository.dart';
import '../design/app_colors.dart';
import '../design/tokens.dart';
import '../widgets/brand.dart';
import 'app_section.dart';
import 'breakpoints.dart';

class Sidebar extends ConsumerWidget {
  const Sidebar({required this.selected, required this.onSelect, super.key});

  static const _wide = 236.0;
  static const _narrow = 84.0;

  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    // Tablets have no room for labels, so only desktop offers the choice.
    final canExpand = ScreenSize.of(context) == ScreenSize.expanded;
    final collapsed =
        !canExpand ||
        (ref.watch(settingsProvider).value?.sidebarCollapsed ?? false);

    return AnimatedContainer(
      duration: context.motion(Motion.transition),
      curve: Motion.curve,
      width: collapsed ? _narrow : _wide,
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(right: BorderSide(color: colors.ink, width: 2.5)),
      ),
      child: SafeArea(
        right: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Labels follow the animated width, so nothing overflows midway.
            final showLabels = constraints.maxWidth > _wide - 24;
            return ListView(
              padding: const EdgeInsets.all(Space.lg),
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    top: Space.sm,
                    bottom: Space.xl,
                  ),
                  child: showLabels
                      ? const BrandLockup()
                      : const Center(child: MascotFace(size: 44)),
                ),
                for (final (index, section) in AppSection.values.indexed)
                  _SidebarItem(
                    icon: index == selected
                        ? section.selectedIcon
                        : section.icon,
                    label: section.label,
                    showLabel: showLabels,
                    selected: index == selected,
                    onTap: () => onSelect(index),
                  ),
                if (canExpand) ...[
                  const SizedBox(height: Space.lg),
                  _SidebarItem(
                    icon: collapsed
                        ? Icons.keyboard_double_arrow_right_rounded
                        : Icons.keyboard_double_arrow_left_rounded,
                    label: collapsed ? 'Expand menu' : 'Collapse menu',
                    showLabel: showLabels,
                    selected: false,
                    onTap: () => ref
                        .read(learnerRepositoryProvider)
                        .setSidebarCollapsed(!collapsed),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.showLabel,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool showLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final item = Material(
      color: selected ? colors.primarySoft : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Corner.control),
        side: selected
            ? BorderSide(color: colors.ink, width: 2)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Row(
            mainAxisAlignment: showLabel
                ? MainAxisAlignment.start
                : MainAxisAlignment.center,
            children: [
              if (showLabel) const SizedBox(width: Space.md),
              Icon(icon, color: selected ? colors.primary : colors.textMuted),
              if (showLabel) ...[
                const SizedBox(width: Space.md),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium?.copyWith(
                      color: selected ? colors.text : colors.textMuted,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.xs),
      child: Semantics(
        button: true,
        selected: selected,
        label: showLabel ? null : label,
        child: showLabel
            ? item
            : Tooltip(message: label, excludeFromSemantics: true, child: item),
      ),
    );
  }
}
