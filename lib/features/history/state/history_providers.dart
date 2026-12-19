import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/day.dart';
import '../../auth/state/auth_providers.dart';
import '../../review/data/review.dart';
import '../../review/state/review_providers.dart';
import '../../rooms/state/room_providers.dart';
import '../../tasks/data/day_tally.dart';
import '../../tasks/state/task_providers.dart';
import '../../tasks/state/today_view.dart';

/// Which month the calendar shows, and which day is selected.
final class HistoryState {
  const HistoryState({required this.month, required this.day});

  /// The first day of the month on show.
  final DateTime month;
  final DateTime day;
}

class HistoryController extends Notifier<HistoryState> {
  @override
  HistoryState build() {
    final today = ref.watch(todayProvider);
    return HistoryState(month: DateTime(today.year, today.month), day: today);
  }

  void selectDay(DateTime day) {
    state = HistoryState(month: state.month, day: dateOnly(day));
  }

  /// Moves the calendar by [delta] months. The selected day becomes today in the
  /// current month, and the 1st in any other month.
  void shiftMonth(int delta) {
    final month = DateTime(state.month.year, state.month.month + delta);
    final today = ref.read(todayProvider);
    final isCurrent = month.year == today.year && month.month == today.month;
    state = HistoryState(month: month, day: isCurrent ? today : month);
  }
}

final historyControllerProvider =
    NotifierProvider<HistoryController, HistoryState>(HistoryController.new);

/// The signed-in person's planned and finished counts for the month on show.
/// Fetched again when today's tasks change, so the calendar never goes stale.
final monthTallyProvider = FutureProvider<Map<int, DayTally>>((ref) async {
  final room = await ref.watch(currentRoomProvider.future);
  final userId = ref.watch(authUserProvider.select((user) => user.value?.id));
  final month = ref.watch(historyControllerProvider.select((s) => s.month));
  ref.watch(todayTasksProvider);
  if (room == null || userId == null) {
    return const <int, DayTally>{};
  }
  return ref
      .watch(taskRepositoryProvider)
      .monthTally(roomId: room.id, userId: userId, month: month);
});

/// Everyone's tasks on the selected day, grouped for display.
final dayViewProvider = FutureProvider<TodayView?>((ref) async {
  final room = await ref.watch(currentRoomProvider.future);
  final userId = ref.watch(authUserProvider.select((user) => user.value?.id));
  final day = ref.watch(historyControllerProvider.select((s) => s.day));
  ref.watch(todayTasksProvider);
  if (room == null || userId == null) {
    return null;
  }
  final names = await ref.watch(roomMembersProvider.future);
  final tasks = await ref
      .watch(taskRepositoryProvider)
      .tasksForDay(roomId: room.id, day: day);
  return TodayView.from(tasks: tasks, myId: userId, names: names);
});

/// The signed-in person's review for the selected day.
final dayReviewProvider = FutureProvider<Review?>((ref) async {
  final room = await ref.watch(currentRoomProvider.future);
  final userId = ref.watch(authUserProvider.select((user) => user.value?.id));
  final day = ref.watch(historyControllerProvider.select((s) => s.day));
  ref.watch(todayReviewProvider);
  if (room == null || userId == null) {
    return null;
  }
  return ref
      .watch(reviewRepositoryProvider)
      .reviewFor(roomId: room.id, userId: userId, day: day);
});
