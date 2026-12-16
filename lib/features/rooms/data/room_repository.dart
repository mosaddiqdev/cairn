import 'package:supabase_flutter/supabase_flutter.dart';

import 'room.dart';

class RoomRepository {
  const RoomRepository(this._client);

  final SupabaseClient _client;

  /// The room the signed-in person belongs to, or null. Row level security only
  /// lets people read rooms they are a member of.
  Future<Room?> currentRoom() async {
    final row = await _client
        .from('rooms')
        .select('id, name, invite_code')
        .limit(1)
        .maybeSingle();
    return row == null ? null : Room.fromMap(row);
  }

  Future<void> createRoom(String name) async {
    await _client.rpc<dynamic>('create_room', params: {'room_name': name});
  }

  Future<void> joinRoom(String code) async {
    await _client.rpc<dynamic>('join_room', params: {'code': code});
  }
}
