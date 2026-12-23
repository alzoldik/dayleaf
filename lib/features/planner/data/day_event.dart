import 'package:dayleaf/features/planner/data/ready_task.dart';
import 'package:dayleaf/shared/dates.dart';

enum EventTint { leaf, sky, plum, clay, sun }

/// Something planned, on one day or every week from that day.
class DayEvent {
  const DayEvent({
    required this.id,
    required this.day,
    required this.title,
    required this.start,
    required this.end,
    this.place = '',
    this.tint = EventTint.leaf,
    this.weekly = false,
    this.ready,
    this.remind,
    this.done = const {},
  });

  factory DayEvent.fromJson(Map<String, dynamic> json) => DayEvent(
    id: json['id'] as String,
    day: dayOf(DateTime.parse(json['day'] as String)),
    title: json['title'] as String,
    start: json['start'] as int,
    end: json['end'] as int,
    place: json['place'] as String? ?? '',
    tint: EventTint.values.byName(json['tint'] as String),
    weekly: json['weekly'] as bool? ?? false,
    // Missing in journals from before these.
    ready: ReadyTask.named(json['ready'] as String?),
    remind: json['remind'] as int?,
    done: {...(json['done'] as List? ?? const []).cast<String>()},
  );

  final String id;
  final DateTime day;
  final String title;

  /// Minutes after midnight.
  final int start;
  final int end;
  final String place;
  final EventTint tint;
  final bool weekly;

  /// The suggestion that gives the name, until the user writes another one.
  final ReadyTask? ready;

  /// Minutes from the reminder to the start, or null without a reminder.
  final int? remind;

  /// The days it was ticked off, by dayKey. A weekly event is done once a week.
  final Set<String> done;

  DayEvent titled(String title) => DayEvent(
    id: id,
    day: day,
    title: title,
    start: start,
    end: end,
    place: place,
    tint: tint,
    weekly: weekly,
    remind: remind,
    done: done,
  );

  DayEvent ticked(DateTime on, {required bool isDone}) => DayEvent(
    id: id,
    day: day,
    title: title,
    start: start,
    end: end,
    place: place,
    tint: tint,
    weekly: weekly,
    ready: ready,
    remind: remind,
    done: isDone ? {...done, dayKey(on)} : ({...done}..remove(dayKey(on))),
  );

  bool isDoneOn(DateTime date) => done.contains(dayKey(date));

  bool isOn(DateTime date) {
    final distance = daysBetween(day, date);
    return distance == 0 || (weekly && distance > 0 && distance % 7 == 0);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'day': dayKey(day),
    'title': title,
    'start': start,
    'end': end,
    'place': place,
    'tint': tint.name,
    'weekly': weekly,
    'ready': ?ready?.name,
    'remind': ?remind,
    if (done.isNotEmpty) 'done': [...done],
  };
}
