import 'package:cairn/core/utils/day.dart';
import 'package:cairn/features/tasks/data/day_tally.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('dayKey pads the month and the day', () {
    expect(dayKey(DateTime(2026, 1, 5)), '2026-01-05');
    expect(dayKey(DateTime(2026, 12, 16)), '2026-12-16');
  });

  test('dateOnly removes the time of day', () {
    expect(dateOnly(DateTime(2026, 12, 16, 23, 59)), DateTime(2026, 12, 16));
  });

  test('weekday and month names', () {
    final day = DateTime(2026, 12, 16);
    expect(weekdayName(day), 'Wednesday');
    expect(monthName(day), 'December');
    expect(dayAndMonth(day), '16 December');
  });

  test('calendar layout starts weeks on Monday', () {
    // 1 December 2026 is a Tuesday, so one empty cell comes first.
    expect(leadingBlanks(DateTime(2026, 12)), 1);
    expect(daysInMonth(DateTime(2026, 12)), 31);
    expect(daysInMonth(DateTime(2028, 2)), 29);
    expect(daysInMonth(DateTime(2027, 2)), 28);
  });

  test('a day is shaded by how much of it was finished', () {
    expect(const DayTally(total: 0, done: 0).level, 0);
    expect(const DayTally(total: 4, done: 0).level, 1);
    expect(const DayTally(total: 4, done: 1).level, 2);
    expect(const DayTally(total: 4, done: 3).level, 3);
    expect(const DayTally(total: 4, done: 4).level, 4);
  });
}
