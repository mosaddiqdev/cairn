import 'package:material_ui/material_ui.dart';

import '../models/task_status.dart';
import '../theme/cairn_colors.dart';
import '../theme/cairn_tokens.dart';
import 'status_icon.dart';

/// One task in a list: a status icon and the title. Done tasks are dimmed.
class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.title,
    required this.status,
    this.onTap,
    this.onLongPress,
    this.trailing,
  });

  final String title;
  final TaskStatus status;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge;
    final end = trailing;
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Row(
          children: [
            StatusIcon(status),
            const SizedBox(width: CairnSpace.md + 2),
            Expanded(
              child: Text(
                title,
                style: status == TaskStatus.done
                    ? style?.copyWith(color: CairnColors.textMuted)
                    : style,
              ),
            ),
            if (end != null) ...[const SizedBox(width: CairnSpace.sm), end],
          ],
        ),
      ),
    );
  }
}
