/// How many tasks one person planned on a day, and how many they finished.
final class DayTally {
  const DayTally({required this.total, required this.done});

  final int total;
  final int done;

  /// 0 nothing planned, 1 planned but none done, 2 under half, 3 over half,
  /// 4 everything done. The History heat map is shaded by this.
  int get level {
    if (total == 0) {
      return 0;
    }
    if (done == 0) {
      return 1;
    }
    final share = done / total;
    if (share < 0.5) {
      return 2;
    }
    return share < 1 ? 3 : 4;
  }
}
