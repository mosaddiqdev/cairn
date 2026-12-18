import '../../../core/models/task_status.dart';
import '../data/task.dart';

/// One friend's day, summarised for the Today screen.
final class FriendDay {
  const FriendDay({
    required this.id,
    required this.name,
    required this.tasks,
    required this.done,
    required this.next,
  });

  final String id;
  final String name;
  final List<Task> tasks;
  final int done;

  /// The first task that is not done, or null.
  final Task? next;
}

/// Today's tasks split up for display, so screens do no filtering themselves.
final class TodayView {
  const TodayView({
    required this.upNext,
    required this.done,
    required this.friends,
  });

  factory TodayView.from({
    required List<Task> tasks,
    required String? myId,
    required Map<String, String> names,
  }) {
    final upNext = <Task>[];
    final done = <Task>[];
    final byFriend = <String, List<Task>>{};

    for (final task in tasks) {
      if (task.userId == myId) {
        (task.status == TaskStatus.done ? done : upNext).add(task);
      } else {
        (byFriend[task.userId] ??= <Task>[]).add(task);
      }
    }

    final friendIds = <String>{
      ...names.keys.where((id) => id != myId),
      ...byFriend.keys,
    };
    final friends = <FriendDay>[
      for (final id in friendIds)
        _friend(id, names[id] ?? 'Friend', byFriend[id]),
    ]..sort((a, b) => a.name.compareTo(b.name));

    return TodayView(upNext: upNext, done: done, friends: friends);
  }

  final List<Task> upNext;
  final List<Task> done;
  final List<FriendDay> friends;

  int get total => upNext.length + done.length;

  static FriendDay _friend(String id, String name, List<Task>? tasks) {
    final list = tasks ?? const <Task>[];
    Task? next;
    var done = 0;
    for (final task in list) {
      if (task.status == TaskStatus.done) {
        done++;
      } else {
        next ??= task;
      }
    }
    return FriendDay(id: id, name: name, tasks: list, done: done, next: next);
  }
}
