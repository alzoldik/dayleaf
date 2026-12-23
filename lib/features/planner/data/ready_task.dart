import 'package:dayleaf/features/planner/data/day_event.dart';

/// What suggestions are sorted into.
enum TaskGroup {
  health,
  work,
  home,
  people,
  me;

  List<ReadyTask> get tasks => [
    for (final task in ReadyTask.values)
      if (task.group == this) task,
  ];
}

/// Common tasks to start from. Their names are among the words of the app, so
/// they follow its language.
enum ReadyTask {
  gym(TaskGroup.health, 60, EventTint.clay),
  walk(TaskGroup.health, 30, EventTint.leaf),
  run(TaskGroup.health, 30, EventTint.leaf),
  stretch(TaskGroup.health, 15, EventTint.sky),
  doctor(TaskGroup.health, 45, EventTint.sky),
  meeting(TaskGroup.work, 45, EventTint.sky),
  study(TaskGroup.work, 90, EventTint.plum),
  focus(TaskGroup.work, 60, EventTint.plum),
  mail(TaskGroup.work, 20, EventTint.sky),
  lesson(TaskGroup.work, 60, EventTint.sun),
  groceries(TaskGroup.home, 60, EventTint.leaf),
  cleaning(TaskGroup.home, 45, EventTint.sky),
  laundry(TaskGroup.home, 30, EventTint.sky),
  cooking(TaskGroup.home, 60, EventTint.sun),
  bills(TaskGroup.home, 15, EventTint.clay),
  callFamily(TaskGroup.people, 20, EventTint.clay),
  coffee(TaskGroup.people, 60, EventTint.sun),
  dinner(TaskGroup.people, 90, EventTint.clay),
  visit(TaskGroup.people, 120, EventTint.leaf),
  birthday(TaskGroup.people, 120, EventTint.plum),
  reading(TaskGroup.me, 30, EventTint.plum),
  film(TaskGroup.me, 120, EventTint.plum),
  haircut(TaskGroup.me, 45, EventTint.sky),
  hobby(TaskGroup.me, 60, EventTint.sun),
  rest(TaskGroup.me, 30, EventTint.leaf);

  const ReadyTask(this.group, this.minutes, this.tint);

  final TaskGroup group;
  final int minutes;
  final EventTint tint;

  static ReadyTask? named(String? name) => values.asNameMap()[name];
}
