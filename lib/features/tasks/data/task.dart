import '../../../core/models/task_status.dart';

final class Task {
  const Task({
    required this.id,
    required this.userId,
    required this.title,
    required this.status,
    required this.position,
  });

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      status: TaskStatus.values.byName(map['status'] as String),
      position: map['position'] as int,
    );
  }

  final String id;
  final String userId;
  final String title;
  final TaskStatus status;
  final int position;

  Task copyWith({TaskStatus? status}) {
    return Task(
      id: id,
      userId: userId,
      title: title,
      status: status ?? this.status,
      position: position,
    );
  }
}
