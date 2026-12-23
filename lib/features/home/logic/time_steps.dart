import 'dart:math';

import 'package:dayleaf/shared/dates.dart';

/// The last minute of a day.
const lastMinute = 24 * 60 - 1;

/// When a new event starts: nine, or the next hour on a day that is further.
int firstStart(DateTime day, DateTime now) {
  final isToday = dayOf(now) == dayOf(day);
  return (isToday ? max(9, now.hour + 1) : 9).clamp(0, 23) * 60;
}

/// [by] hours later or earlier. Stops at the ends of the day.
int stepHour(int minutes, int by) =>
    (minutes ~/ 60 + by).clamp(0, 23) * 60 + minutes % 60;

/// To the next full five minutes, and around within the hour.
int stepMinute(int minutes, int by) {
  final hour = minutes ~/ 60;
  final minute = minutes % 60;
  final fives = by > 0 ? minute ~/ 5 + by : (minute + 4) ~/ 5 + by;
  return hour * 60 + fives * 5 % 60;
}

int swapHalf(int minutes) => (minutes + 12 * 60) % (24 * 60);
