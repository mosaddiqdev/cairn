import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/cairn_colors.dart';
import '../../../core/theme/cairn_tokens.dart';
import '../../../core/widgets/cairn_button.dart';
import '../../../core/widgets/cairn_text_field.dart';
import '../../../core/widgets/form_error.dart';
import '../state/task_providers.dart';

Future<void> showAddTaskSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: CairnColors.raised,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(CairnRadius.container),
      ),
    ),
    builder: (context) => const AddTaskSheet(),
  );
}

class AddTaskSheet extends ConsumerStatefulWidget {
  const AddTaskSheet({super.key});

  @override
  ConsumerState<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends ConsumerState<AddTaskSheet> {
  final _title = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) {
      return;
    }
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Write what you will do.');
      return;
    }
    if (title.length > 200) {
      setState(() => _error = 'Use up to 200 characters.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(todayTasksProvider.notifier).add(title);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on Exception {
      if (mounted) {
        setState(() {
          _error = "Couldn't add the task. Check your connection and try again.";
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        CairnSpace.xl - 4,
        CairnSpace.md,
        CairnSpace.xl - 4,
        CairnSpace.xl + MediaQuery.viewInsetsOf(context).bottom,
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
          const SizedBox(height: CairnSpace.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Add a task',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              CairnButton(
                label: 'Cancel',
                variant: CairnButtonVariant.ghost,
                expand: false,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: CairnSpace.md),
          CairnTextField(
            label: 'What will you do?',
            controller: _title,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: CairnSpace.lg),
          FormError(_error),
          CairnButton(
            label: 'Add task',
            loading: _loading,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
