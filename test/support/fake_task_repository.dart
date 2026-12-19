import 'package:cairn/core/models/task_status.dart';
import 'package:cairn/features/tasks/data/day_tally.dart';
import 'package:cairn/features/tasks/data/task.dart';
import 'package:cairn/features/tasks/data/task_repository.dart';

/// An in-memory stand-in for the real repository, so tests never touch Supabase.
class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository(this.tasks);

  final List<Task> tasks;
  final Map<String, TaskStatus> statuses = {};
  bool markedPendingMissed = false;
  int _next = 100;

  @override
  Future<List<Task>> tasksForDay({
    required String roomId,
    required DateTime day,
  }) async => List.of(tasks);

  /// Pretends every task belongs to today, so the calendar has one shaded day.
  @override
  Future<Map<int, DayTally>> monthTally({
    required String roomId,
    required String userId,
    required DateTime month,
  }) async {
    final mine = tasks.where((task) => task.userId == userId).toList();
    if (mine.isEmpty) {
      return {};
    }
    final done = mine.where((task) => task.status == TaskStatus.done).length;
    return {DateTime.now().day: DayTally(total: mine.length, done: done)};
  }

  @override
  Future<Task> add({
    required String roomId,
    required String userId,
    required DateTime day,
    required String title,
    required int position,
  }) async {
    final task = Task(
      id: 'new${_next++}',
      userId: userId,
      title: title,
      status: TaskStatus.pending,
      position: position,
    );
    tasks.add(task);
    return task;
  }

  @override
  Future<void> setStatus(String id, TaskStatus status) async {
    statuses[id] = status;
  }

  @override
  Future<void> markPendingMissed({
    required String roomId,
    required String userId,
    required DateTime day,
  }) async {
    markedPendingMissed = true;
    for (var i = 0; i < tasks.length; i++) {
      if (tasks[i].userId == userId && tasks[i].status == TaskStatus.pending) {
        tasks[i] = tasks[i].copyWith(status: TaskStatus.missed);
      }
    }
  }

  @override
  Future<void> delete(String id) async {
    tasks.removeWhere((task) => task.id == id);
  }
}
