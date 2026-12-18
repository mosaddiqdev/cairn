import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';

import '../../../core/models/task_status.dart';
import '../../../core/theme/cairn_colors.dart';
import '../../../core/theme/cairn_tokens.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/avatar.dart';
import '../../../core/widgets/cairn_button.dart';
import '../../../core/widgets/cairn_stack.dart';
import '../../../core/widgets/form_error.dart';
import '../../../core/widgets/screen_title.dart';
import '../../../core/widgets/task_row.dart';
import '../../review/state/review_providers.dart';
import '../data/task.dart';
import '../state/task_providers.dart';
import '../state/today_view.dart';
import 'add_task_sheet.dart';
import 'status_sheet.dart';

const _saveError = "Couldn't save that. Check your connection and try again.";

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen>
    with WidgetsBindingObserver {
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(todayProvider);
      ref.invalidate(todayTasksProvider);
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(todayTasksProvider);
    await ref
        .read(todayTasksProvider.future)
        .then<void>((_) {}, onError: (Object _) {});
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _error = null);
    try {
      await action();
    } on Exception {
      if (mounted) {
        setState(() => _error = _saveError);
      }
    }
  }

  Future<void> _toggle(Task task) {
    final next = task.status == TaskStatus.done
        ? TaskStatus.pending
        : TaskStatus.done;
    return _run(
      () => ref.read(todayTasksProvider.notifier).setStatus(task, next),
    );
  }

  Future<void> _showStatus(Task task) {
    return showStatusSheet(
      context: context,
      task: task,
      onStatus: (status) => _run(
        () => ref.read(todayTasksProvider.notifier).setStatus(task, status),
      ),
      onDelete: () =>
          _run(() => ref.read(todayTasksProvider.notifier).delete(task)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final tasks = ref.watch(todayTasksProvider);
    final view = ref.watch(todayViewProvider);
    final reviewed = ref.watch(todayReviewProvider).value != null;

    if (view == null) {
      return SafeArea(
        child: Center(
          child: tasks.hasError
              ? Padding(
                  padding: const EdgeInsets.all(CairnSpace.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Couldn't load today. Check your connection and try again.",
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: CairnSpace.lg),
                      CairnButton(
                        label: 'Try again',
                        expand: false,
                        onPressed: () => ref.invalidate(todayTasksProvider),
                      ),
                    ],
                  ),
                )
              : const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: CairnColors.textMuted,
                  ),
                ),
        ),
      );
    }

    final friend = view.friends.isEmpty ? null : view.friends.first;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _refresh,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: CairnSpace.xl - 4),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: CairnSpace.xl),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ScreenTitle(weekdayName(today)),
                            const SizedBox(height: 6),
                            Text(
                              dayAndMonth(today),
                              style: textTheme.bodyMedium?.copyWith(
                                color: CairnColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _AddButton(
                        key: const Key('add-task'),
                        onPressed: () => showAddTaskSheet(context),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(top: CairnSpace.xl),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CairnColumn(
                        name: 'You',
                        total: view.total,
                        done: view.done.length,
                        color: CairnColors.accent,
                      ),
                      if (friend != null)
                        _CairnColumn(
                          name: friend.name,
                          total: friend.tasks.length,
                          done: friend.done,
                          color: CairnColors.textMuted,
                        ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(child: FormError(_error)),
              if (view.total == 0)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: CairnSpace.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "No tasks yet. Add what you'll do today.",
                          style: textTheme.bodyLarge?.copyWith(
                            color: CairnColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: CairnSpace.lg),
                        CairnButton(
                          label: 'Add a task',
                          variant: CairnButtonVariant.secondary,
                          expand: false,
                          onPressed: () => showAddTaskSheet(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ..._section(title: 'Up next', tasks: view.upNext, muted: false),
              ..._section(title: 'Done', tasks: view.done, muted: true),
              SliverList.builder(
                itemCount: view.friends.length,
                itemBuilder: (context, index) =>
                    _FriendRow(view.friends[index]),
              ),
              if (view.total > 0)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: CairnSpace.xl),
                    child: CairnButton(
                      label: reviewed ? 'Edit your review' : 'Review your day',
                      variant: CairnButtonVariant.secondary,
                      icon: PhosphorIconsRegular.notePencil,
                      onPressed: () => context.push('/review'),
                    ),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: CairnSpace.xl)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _section({
    required String title,
    required List<Task> tasks,
    required bool muted,
  }) {
    if (tasks.isEmpty) {
      return const [];
    }
    final textTheme = Theme.of(context).textTheme;
    final heading = textTheme.titleMedium;
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: CairnSpace.xl, bottom: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: muted
                    ? heading?.copyWith(color: CairnColors.textMuted)
                    : heading,
              ),
              Text(
                '${tasks.length}',
                style: textTheme.bodyMedium?.copyWith(
                  color: CairnColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
      SliverList.separated(
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return TaskRow(
            key: ValueKey(task.id),
            title: task.title,
            status: task.status,
            onTap: () => _toggle(task),
            onLongPress: () => _showStatus(task),
          );
        },
        separatorBuilder: (context, index) => const Divider(indent: 34),
      ),
    ];
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add task',
      child: ExcludeSemantics(
        child: Material(
          color: CairnColors.text,
          borderRadius: BorderRadius.circular(CairnRadius.container),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(CairnRadius.container),
            child: const SizedBox.square(
              dimension: 44,
              child: Icon(
                PhosphorIconsRegular.plus,
                size: 22,
                color: CairnColors.canvas,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CairnColumn extends StatelessWidget {
  const _CairnColumn({
    required this.name,
    required this.total,
    required this.done,
    required this.color,
  });

  final String name;
  final int total;
  final int done;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      label: total == 0
          ? '$name has nothing planned'
          : '$name finished $done of $total tasks',
      child: ExcludeSemantics(
        child: Column(
          children: [
            CairnStack(total: total, filled: done, color: color),
            const SizedBox(height: CairnSpace.sm),
            Container(width: 132, height: 1, color: CairnColors.border),
            const SizedBox(height: CairnSpace.md),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: CairnSpace.sm),
                Text(
                  total == 0 ? 'Nothing planned' : '$done of $total',
                  style: textTheme.bodyMedium?.copyWith(
                    color: CairnColors.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FriendRow extends StatelessWidget {
  const _FriendRow(this.friend);

  final FriendDay friend;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final next = friend.next;
    final summary = friend.tasks.isEmpty
        ? 'No tasks yet'
        : next == null
        ? 'All done'
        : 'Next: ${next.title}';

    return Padding(
      padding: const EdgeInsets.only(top: CairnSpace.lg),
      child: Row(
        children: [
          Avatar(friend.name),
          const SizedBox(width: CairnSpace.md + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  friend.name,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  summary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: CairnColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
