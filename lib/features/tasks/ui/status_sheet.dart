import 'package:material_ui/material_ui.dart';

import '../../../core/models/task_status.dart';
import '../../../core/theme/cairn_colors.dart';
import '../../../core/theme/cairn_tokens.dart';
import '../../../core/widgets/cairn_button.dart';
import '../../../core/widgets/status_icon.dart';
import '../data/task.dart';

/// Opened by pressing and holding a task: set any status, or delete the task.
Future<void> showStatusSheet({
  required BuildContext context,
  required Task task,
  required ValueChanged<TaskStatus> onStatus,
  required VoidCallback onDelete,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: CairnColors.raised,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(CairnRadius.container),
      ),
    ),
    builder: (context) => _StatusSheet(
      task: task,
      onStatus: onStatus,
      onDelete: onDelete,
    ),
  );
}

class _StatusSheet extends StatelessWidget {
  const _StatusSheet({
    required this.task,
    required this.onStatus,
    required this.onDelete,
  });

  final Task task;
  final ValueChanged<TaskStatus> onStatus;
  final VoidCallback onDelete;

  static const _options = [
    TaskStatus.done,
    TaskStatus.partial,
    TaskStatus.missed,
    TaskStatus.pending,
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          CairnSpace.xl - 4,
          CairnSpace.md,
          CairnSpace.xl - 4,
          CairnSpace.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: CairnColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: CairnSpace.lg),
            Text(task.title, style: textTheme.titleMedium),
            const SizedBox(height: CairnSpace.sm),
            for (final status in _options)
              InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                  onStatus(status);
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: Row(
                    children: [
                      StatusIcon(status),
                      const SizedBox(width: CairnSpace.md + 2),
                      Expanded(
                        child: Text(
                          status == TaskStatus.pending
                              ? 'Not done yet'
                              : status.label,
                          style: textTheme.bodyLarge,
                        ),
                      ),
                      if (status == task.status)
                        const Icon(
                          Icons.check,
                          size: 20,
                          color: CairnColors.textMuted,
                        ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: CairnSpace.sm),
            CairnButton(
              label: 'Delete task',
              variant: CairnButtonVariant.destructive,
              onPressed: () {
                Navigator.of(context).pop();
                onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }
}
