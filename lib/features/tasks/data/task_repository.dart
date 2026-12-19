import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/models/task_status.dart';
import '../../../core/utils/day.dart';
import 'day_tally.dart';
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

  /// One person's planned and finished counts for each day of a month, keyed by
  /// the day of the month. Days with no tasks are missing.
  Future<Map<int, DayTally>> monthTally({
    required String roomId,
    required String userId,
    required DateTime month,
  }) async {
    final first = DateTime(month.year, month.month);
    final last = DateTime(month.year, month.month + 1, 0);
    final rows = await _client
        .from('tasks')
        .select('day, status')
        .eq('room_id', roomId)
        .eq('user_id', userId)
        .gte('day', dayKey(first))
        .lte('day', dayKey(last));

    final tally = <int, DayTally>{};
    for (final row in rows) {
      final day = int.parse((row['day'] as String).substring(8, 10));
      final isDone = row['status'] == TaskStatus.done.name;
      final current = tally[day] ?? const DayTally(total: 0, done: 0);
      tally[day] = DayTally(
        total: current.total + 1,
        done: current.done + (isDone ? 1 : 0),
      );
    }
    return tally;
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
