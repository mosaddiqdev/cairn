import 'package:cairn/core/models/task_status.dart';
import 'package:cairn/features/tasks/data/task.dart';
import 'package:cairn/features/tasks/state/today_view.dart';
import 'package:flutter_test/flutter_test.dart';

Task _task(String id, String userId, TaskStatus status) => Task(
  id: id,
  userId: userId,
  title: 'Task $id',
  status: status,
  position: 0,
);

void main() {
  test('splits my tasks into up next and done', () {
    final view = TodayView.from(
      tasks: [
        _task('a', 'me', TaskStatus.pending),
        _task('b', 'me', TaskStatus.done),
        _task('c', 'me', TaskStatus.partial),
      ],
      myId: 'me',
      names: const {'me': 'Ana'},
    );

    expect(view.upNext.map((t) => t.id), ['a', 'c']);
    expect(view.done.map((t) => t.id), ['b']);
    expect(view.total, 3);
    expect(view.friends, isEmpty);
  });

  test('summarises each friend, including friends with no tasks', () {
    final view = TodayView.from(
      tasks: [
        _task('a', 'zed', TaskStatus.done),
        _task('b', 'zed', TaskStatus.pending),
        _task('c', 'ben', TaskStatus.done),
      ],
      myId: 'me',
      names: const {'me': 'Ana', 'zed': 'Zed', 'ben': 'Ben', 'kim': 'Kim'},
    );

    expect(view.friends.map((f) => f.name), ['Ben', 'Kim', 'Zed']);
    final zed = view.friends.last;
    expect(zed.done, 1);
    expect(zed.next?.id, 'b');
    expect(view.friends.first.next, isNull);
    expect(view.friends[1].tasks, isEmpty);
  });

  test('names a friend Friend when their name is unknown', () {
    final view = TodayView.from(
      tasks: [_task('a', 'x', TaskStatus.pending)],
      myId: 'me',
      names: const {},
    );

    expect(view.friends.single.name, 'Friend');
  });
}
