import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/shared/dates.dart';

/// An iPhone keeps the next 64 notifications of an app. A few stay free for the
/// ones that are put off.
const reminderLimit = 58;

/// How long before a task the user can be reminded, in minutes.
enum RemindTime {
  now(0),
  ten(10),
  hour(60);

  const RemindTime(this.minutes);

  final int minutes;

  static RemindTime? of(int? minutes) {
    for (final time in values) {
      if (time.minutes == minutes) return time;
    }
    return null;
  }
}

/// The next reminders, the earliest first. A task that is done has none.
List<({DayEvent event, DateTime day, DateTime at})> nextReminders(
  List<DayEvent> events,
  DateTime now, {
  int limit = reminderLimit,
}) {
  final today = dayOf(now);
  final next = <({DayEvent event, DateTime day, DateTime at})>[];
  for (final event in events) {
    final remind = event.remind;
    if (remind == null) continue;
    final wait = daysBetween(event.day, today);
    // The first day that can still have one, and no more weeks than would fit.
    final first = event.weekly && wait > 0 ? (wait ~/ 7) * 7 : 0;
    final count = event.weekly ? limit + 2 : 1;
    for (var i = 0; i < count; i++) {
      final day = addDays(event.day, first + i * 7);
      final at = DateTime(
        day.year,
        day.month,
        day.day,
        0,
        event.start - remind,
      );
      if (!at.isAfter(now) || event.isDoneOn(day)) continue;
      next.add((event: event, day: day, at: at));
    }
  }
  next.sort((a, b) => a.at.compareTo(b.at));
  return next.take(limit).toList();
}
