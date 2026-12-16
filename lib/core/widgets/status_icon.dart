import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../models/task_status.dart';
import '../theme/cairn_colors.dart';

/// A task status as an icon plus color, with a label for screen readers.
class StatusIcon extends StatelessWidget {
  const StatusIcon(this.status, {super.key, this.size = 20});

  final TaskStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (status) {
      TaskStatus.pending => (
        PhosphorIconsRegular.circle,
        CairnColors.textFaint,
      ),
      TaskStatus.done => (PhosphorIconsFill.checkCircle, CairnColors.success),
      TaskStatus.partial => (PhosphorIconsFill.circleHalf, CairnColors.warning),
      TaskStatus.missed => (PhosphorIconsFill.xCircle, CairnColors.danger),
    };
    return Icon(icon, size: size, color: color, semanticLabel: status.label);
  }
}
