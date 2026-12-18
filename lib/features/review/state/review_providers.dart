import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/state/auth_providers.dart';
import '../../rooms/state/room_providers.dart';
import '../../tasks/state/task_providers.dart';
import '../data/review.dart';
import '../data/review_repository.dart';

final reviewRepositoryProvider = Provider<ReviewRepository>(
  (ref) => ReviewRepository(ref.watch(supabaseClientProvider)),
);

/// The signed-in person's review for today, or null if they have not written one.
final todayReviewProvider = FutureProvider<Review?>((ref) async {
  final room = await ref.watch(currentRoomProvider.future);
  final userId = ref.watch(authUserProvider.select((user) => user.value?.id));
  if (room == null || userId == null) {
    return null;
  }
  return ref
      .watch(reviewRepositoryProvider)
      .reviewFor(
        roomId: room.id,
        userId: userId,
        day: ref.watch(todayProvider),
      );
});
