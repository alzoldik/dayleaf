/// Days are plain dates at midnight. Adding days goes through the calendar, not
/// through hours, so a change to summer time cannot move a date.
DateTime dayOf(DateTime time) => DateTime(time.year, time.month, time.day);

DateTime addDays(DateTime day, int count) =>
    DateTime(day.year, day.month, day.day + count);

int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

DateTime mondayOf(DateTime day) => addDays(day, 1 - day.weekday);

/// The start of the week that [day] is in, when weeks start with [weekday].
DateTime weekStartOf(DateTime day, int weekday) =>
    addDays(day, -((day.weekday - weekday) % 7));

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// The ISO week number: week 1 holds the first Thursday of the year.
int weekNumber(DateTime day) {
  final thursday = addDays(mondayOf(day), 3);
  return daysBetween(DateTime(thursday.year), thursday) ~/ 7 + 1;
}

/// 2026-07-21, used as a key when saving.
String dayKey(DateTime day) =>
    '${day.year}-${'${day.month}'.padLeft(2, '0')}-${'${day.day}'.padLeft(2, '0')}';

/// The hour from 1 to 12.
int hourOnClock(int minutes) => (minutes ~/ 60 + 11) % 12 + 1;
