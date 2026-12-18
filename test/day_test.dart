import 'package:cairn/core/utils/day.dart';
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
    expect(dayAndMonth(day), '16 December');
  });
}
