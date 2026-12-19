const _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// A calendar date in local time, with the time of day removed.
DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// The `yyyy-MM-dd` text the database stores for a day.
String dayKey(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year}-$month-$day';
}

String weekdayName(DateTime value) => _weekdays[value.weekday - 1];

String monthName(DateTime value) => _months[value.month - 1];

/// For example "16 December".
String dayAndMonth(DateTime value) => '${value.day} ${monthName(value)}';

int daysInMonth(DateTime value) => DateTime(value.year, value.month + 1, 0).day;

/// How many empty cells come before the 1st when weeks start on Monday.
int leadingBlanks(DateTime value) =>
    DateTime(value.year, value.month).weekday - 1;
