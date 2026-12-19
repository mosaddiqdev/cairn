import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/models/task_status.dart';
import '../../../core/utils/day.dart';
import 'task.dart';

class TaskRepository {
  const TaskRepository(this._client);

  final SupabaseClient _client;

  static const _columns = 'id, user_id, title, status, position';

  /// Everyone's tasks in the room for one day. Row level security only returns
  /// rooms the person belongs to.
  Future<List<Task>> tasksForDay({
    required String roomId,
    required DateTime day,
  }) async {
    final rows = await _client
        .from('tasks')
        .select(_columns)
        .eq('room_id', roomId)
        .eq('day', dayKey(day))
        .order('position')
        .order('created_at');
    return [for (final row in rows) Task.fromMap(row)];
  }

  Future<Task> add({
    required String roomId,
    required String userId,
    required DateTime day,
    required String title,
    required int position,
  }) async {
    final row = await _client
        .from('tasks')
        .insert({
          'room_id': roomId,
          'user_id': userId,
          'day': dayKey(day),
          'title': title,
          'position': position,
        })
        .select(_columns)
        .single();
    return Task.fromMap(row);
  }

  Future<void> setStatus(String id, TaskStatus status) async {
    await _client.from('tasks').update({'status': status.name}).eq('id', id);
  }

  /// Used when a review is saved: anything still unmarked becomes missed.
  Future<void> markPendingMissed({
    required String roomId,
    required String userId,
    required DateTime day,
  }) async {
    await _client
        .from('tasks')
        .update({'status': TaskStatus.missed.name})
        .eq('room_id', roomId)
        .eq('user_id', userId)
        .eq('day', dayKey(day))
        .eq('status', TaskStatus.pending.name);
  }

  Future<void> delete(String id) async {
    await _client.from('tasks').delete().eq('id', id);
  }
}
