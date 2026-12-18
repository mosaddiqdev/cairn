import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/utils/day.dart';
import 'review.dart';

class ReviewRepository {
  const ReviewRepository(this._client);

  final SupabaseClient _client;

  Future<Review?> reviewFor({
    required String roomId,
    required String userId,
    required DateTime day,
  }) async {
    final row = await _client
        .from('reviews')
        .select('mood, note')
        .eq('room_id', roomId)
        .eq('user_id', userId)
        .eq('day', dayKey(day))
        .maybeSingle();
    return row == null ? null : Review.fromMap(row);
  }

  /// One review per person per day: saving again replaces the earlier one.
  Future<void> save({
    required String roomId,
    required String userId,
    required DateTime day,
    required int? mood,
    required String note,
  }) async {
    await _client.from('reviews').upsert({
      'room_id': roomId,
      'user_id': userId,
      'day': dayKey(day),
      'mood': mood,
      'note': note,
    }, onConflict: 'room_id,user_id,day');
  }
}
