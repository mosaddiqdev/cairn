import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../core/models/task_status.dart';
import '../../../core/theme/cairn_colors.dart';
import '../../../core/theme/cairn_tokens.dart';
import '../../../core/theme/cairn_type.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/cairn_button.dart';
import '../../../core/widgets/cairn_stack.dart';
import '../../../core/widgets/cairn_text_field.dart';
import '../../../core/widgets/form_error.dart';
import '../../../core/widgets/screen_title.dart';
import '../../../core/widgets/task_row.dart';
import '../../auth/state/auth_providers.dart';
import '../../rooms/state/room_providers.dart';
import '../../tasks/data/task.dart';
import '../../tasks/state/task_providers.dart';
import '../../tasks/ui/status_sheet.dart';
import '../state/review_providers.dart';

/// End of day: mark what happened to the unfinished tasks, pick a mood, write a note.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  static const _moods = ['Rough', 'Meh', 'Okay', 'Good', 'Great'];

  final _note = TextEditingController();
  int? _mood;
  bool _prefilled = false;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    ref.listenManual(todayReviewProvider, (_, next) {
      final review = next.value;
      if (review != null && !_prefilled) {
        _prefilled = true;
        setState(() {
          _mood = review.mood;
          _note.text = review.note;
        });
      }
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final room = ref.read(currentRoomProvider).value;
    final user = ref.read(authUserProvider).value;
    if (_loading || room == null || user == null) {
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final day = ref.read(todayProvider);
      await ref
          .read(reviewRepositoryProvider)
          .save(
            roomId: room.id,
            userId: user.id,
            day: day,
            mood: _mood,
            note: _note.text.trim(),
          );
      await ref
          .read(taskRepositoryProvider)
          .markPendingMissed(roomId: room.id, userId: user.id, day: day);
      ref.invalidate(todayTasksProvider);
      ref.invalidate(todayReviewProvider);
      if (mounted) {
        context.pop();
      }
    } on Exception {
      if (mounted) {
        setState(() {
          _error =
              "Couldn't save your review. Check your connection and try again.";
          _loading = false;
        });
      }
    }
  }

  Future<void> _setStatus(Task task, TaskStatus status) async {
    try {
      await ref.read(todayTasksProvider.notifier).setStatus(task, status);
    } on Exception {
      if (mounted) {
        setState(() => _error = "Couldn't save that. Try again.");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final view = ref.watch(todayViewProvider);
    final textTheme = Theme.of(context).textTheme;
    final done = view?.done.length ?? 0;
    final total = view?.total ?? 0;
    final unfinished = view?.upNext ?? const <Task>[];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(
                  CairnSpace.xl - 4,
                  CairnSpace.sm,
                  CairnSpace.xl - 4,
                  CairnSpace.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CairnButton(
                      label: 'Today',
                      variant: CairnButtonVariant.ghost,
                      expand: false,
                      icon: PhosphorIconsRegular.caretLeft,
                      onPressed: () => context.pop(),
                    ),
                    const SizedBox(height: CairnSpace.sm),
                    Text(
                      '${weekdayName(today)}, ${dayAndMonth(today)}',
                      style: textTheme.bodyMedium?.copyWith(
                        color: CairnColors.textMuted,
                      ),
                    ),
                    const ScreenTitle('Review'),
                    const SizedBox(height: CairnSpace.xl),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        CairnStack(total: total, filled: done),
                        const SizedBox(width: CairnSpace.lg),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  total == 0
                                      ? 'No tasks today.'
                                      : 'You finished $done of $total tasks.',
                                  style: textTheme.titleLarge,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  unfinished.isEmpty
                                      ? 'Nothing left to mark.'
                                      : 'Mark what happened to the rest.',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: CairnColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (unfinished.isNotEmpty) ...[
                      const SizedBox(height: CairnSpace.xl),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Not finished', style: textTheme.titleMedium),
                          Text(
                            '${unfinished.length}',
                            style: textTheme.bodyMedium?.copyWith(
                              color: CairnColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      for (var i = 0; i < unfinished.length; i++) ...[
                        if (i > 0) const Divider(indent: 34),
                        TaskRow(
                          key: ValueKey(unfinished[i].id),
                          title: unfinished[i].title,
                          status: unfinished[i].status,
                          trailing: _StatusChip(unfinished[i].status),
                          onTap: () => showStatusSheet(
                            context: context,
                            task: unfinished[i],
                            onStatus: (status) =>
                                _setStatus(unfinished[i], status),
                            onDelete: () => ref
                                .read(todayTasksProvider.notifier)
                                .delete(unfinished[i]),
                          ),
                        ),
                      ],
                      const SizedBox(height: CairnSpace.sm),
                      Text(
                        'Anything you leave unmarked is saved as missed.',
                        style: textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: CairnSpace.xl),
                    Text('How did the day feel?', style: textTheme.labelLarge),
                    const SizedBox(height: CairnSpace.sm),
                    Row(
                      spacing: 6,
                      children: [
                        for (var i = 0; i < _moods.length; i++)
                          Expanded(
                            child: _MoodButton(
                              label: _moods[i],
                              selected: _mood == i + 1,
                              onTap: () => setState(
                                () => _mood = _mood == i + 1 ? null : i + 1,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: CairnSpace.xl),
                    CairnTextField(
                      label: unfinished.isEmpty
                          ? 'How did it go?'
                          : 'What got in the way?',
                      controller: _note,
                      minLines: 3,
                      maxLines: 6,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      inputFormatters: [LengthLimitingTextInputFormatter(2000)],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CairnSpace.xl - 4,
                CairnSpace.sm,
                CairnSpace.xl - 4,
                CairnSpace.lg,
              ),
              child: Column(
                children: [
                  FormError(_error),
                  CairnButton(
                    label: 'Save review',
                    loading: _loading,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoodButton extends StatelessWidget {
  const _MoodButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: ExcludeSemantics(
        child: Material(
          color: selected ? CairnColors.accentMuted : CairnColors.raised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CairnRadius.control),
            side: BorderSide(
              color: selected ? CairnColors.accent : CairnColors.border,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(CairnRadius.control),
            child: SizedBox(
              height: 48,
              child: Center(
                child: Text(
                  label,
                  style: CairnType.sans(14, weight: FontWeight.w500),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final (String label, Color color, Color background) = switch (status) {
      TaskStatus.partial => (
        'Partial',
        CairnColors.warning,
        CairnColors.warningMuted,
      ),
      TaskStatus.missed => (
        'Missed',
        CairnColors.danger,
        CairnColors.dangerMuted,
      ),
      _ => ('Not marked', CairnColors.textMuted, CairnColors.raised),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(CairnRadius.control),
      ),
      child: Text(
        label,
        style: CairnType.sans(
          12,
          weight: FontWeight.w500,
          color: color,
          height: 1.3,
        ),
      ),
    );
  }
}
