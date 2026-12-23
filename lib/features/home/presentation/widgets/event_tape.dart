import 'package:flutter/widgets.dart';

import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/looks/look_kit.dart';

/// The strip a task is written on.
class EventTape extends CustomPainter {
  const EventTape(
    this.kit,
    this.tint, {
    this.done = 0,
    required this.fromRight,
  });

  final LookKit kit;
  final EventTint tint;

  /// It fades from 0 to 1, when the task is done.
  final double done;
  final bool fromRight;

  @override
  void paint(Canvas canvas, Size size) =>
      kit.paintTask(canvas, size, tint, done: done, fromRight: fromRight);

  @override
  bool shouldRepaint(EventTape old) =>
      old.kit != kit ||
      old.tint != tint ||
      old.done != done ||
      old.fromRight != fromRight;
}
