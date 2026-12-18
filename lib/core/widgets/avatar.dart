import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';
import '../theme/cairn_type.dart';

/// A round avatar showing a person's first letter.
class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, this.size = 36});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initial = name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: CairnColors.overlay,
          shape: BoxShape.circle,
        ),
        child: Text(
          initial,
          style: CairnType.sans(14, weight: FontWeight.w600, height: 1),
        ),
      ),
    );
  }
}
