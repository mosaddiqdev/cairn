import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/state/auth_providers.dart';
import '../data/room.dart';
import '../data/room_repository.dart';

final roomRepositoryProvider = Provider<RoomRepository>(
  (ref) => RoomRepository(ref.watch(supabaseClientProvider)),
);

/// The room of the signed-in person. Fetched again only when the person changes
/// or when a screen calls `ref.invalidate` after creating or joining a room.
final currentRoomProvider = FutureProvider<Room?>((ref) async {
  final userId = ref.watch(authUserProvider.select((user) => user.value?.id));
  if (userId == null) {
    return null;
  }
  return ref.watch(roomRepositoryProvider).currentRoom();
});

/// Who is in the room: display names by user id.
final roomMembersProvider = FutureProvider<Map<String, String>>((ref) async {
  final room = await ref.watch(currentRoomProvider.future);
  if (room == null) {
    return const <String, String>{};
  }
  return ref.watch(roomRepositoryProvider).memberNames();
});
