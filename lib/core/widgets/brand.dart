import 'package:material_ui/material_ui.dart';

import '../design/app_colors.dart';
import '../design/tokens.dart';

/// Close crop of the egg teacher, readable at small sizes.
class MascotFace extends StatelessWidget {
  const MascotFace({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * 0.3),
    child: Image.asset(
      'assets/brand/mascot_face.png',
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    ),
  );
}

class BrandLockup extends StatelessWidget {
  const BrandLockup({super.key});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const MascotFace(size: 44),
      const SizedBox(width: Space.md),
      Expanded(
        child: Text(
          'Tapzlingo',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleLarge?.copyWith(
            color: context.colors.primary,
          ),
        ),
      ),
    ],
  );
}
