import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/task_status.dart';
import '../../../core/utils/day.dart';
import '../../auth/state/auth_providers.dart';
import '../../rooms/state/room_providers.dart';
import '../data/task.dart';
import '../data/task_repository.dart';
import 'today_view.dart';

final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => TaskRepository(ref.watch(supabaseClientProvider)),
);

/// Today's date in local time. Invalidated when the app comes back to the front.
final todayProvider = Provider<DateTime>((ref) => dateOnly(DateTime.now()));

/// Everyone's tasks in the room for today. Changes are shown at once and rolled
/// back if saving fails.
class TodayTasks extends AsyncNotifier<List<Task>> {
  @override
  Future<List<Task>> build() async {
    final room = await ref.watch(currentRoomProvider.future);
    if (room == null) {
      return const <Task>[];
    }
    final day = ref.watch(todayProvider);
    return ref
        .watch(taskRepositoryProvider)
        .tasksForDay(roomId: room.id, day: day);
  }

  Future<void> add(String title) async {
    final room = ref.read(currentRoomProvider).value;
    final user = ref.read(authUserProvider).value;
    if (room == null || user == null) {
      return;
    }
    final current = state.value ?? const <Task>[];
    final created = await ref
        .read(taskRepositoryProvider)
        .add(
          roomId: room.id,
          userId: user.id,
          day: ref.read(todayProvider),
          title: title,
          position: current.where((task) => task.userId == user.id).length,
        );
    state = AsyncData([...current, created]);
  }

  Future<void> setStatus(Task task, TaskStatus status) async {
    final before = state.value ?? const <Task>[];
    state = AsyncData([
      for (final item in before)
        if (item.id == task.id) item.copyWith(status: status) else item,
    ]);
    try {
      await ref.read(taskRepositoryProvider).setStatus(task.id, status);
    } on Exception {
      state = AsyncData(before);
      rethrow;
    }
  }

  Future<void> delete(Task task) async {
    final before = state.value ?? const <Task>[];
    state = AsyncData([
      for (final item in before)
        if (item.id != task.id) item,
    ]);
    try {
      await ref.read(taskRepositoryProvider).delete(task.id);
    } on Exception {
      state = AsyncData(before);
      rethrow;
    }
  }
}

final todayTasksProvider = AsyncNotifierProvider<TodayTasks, List<Task>>(
  TodayTasks.new,
);

/// Today's tasks grouped for the screen, or null until they have loaded.
final todayViewProvider = Provider<TodayView?>((ref) {
  final tasks = ref.watch(todayTasksProvider).value;
  if (tasks == null) {
    return null;
  }
  final myId = ref.watch(authUserProvider.select((user) => user.value?.id));
  final names =
      ref.watch(roomMembersProvider).value ?? const <String, String>{};
  return TodayView.from(tasks: tasks, myId: myId, names: names);
});
