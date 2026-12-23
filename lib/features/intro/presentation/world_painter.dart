import 'package:flutter/widgets.dart';

import 'package:dayleaf/features/intro/logic/intro_layout.dart';
import 'package:dayleaf/looks/world.dart';

/// The land behind the pad, or what stands in front of it.
class WorldPainter extends CustomPainter {
  WorldPainter({
    required this.world,
    required this.layout,
    required this.hour,
    required this.clock,
    required this.gust,
    this.inFront = false,
  }) : super(repaint: Listenable.merge([hour, clock, gust]));

  final World world;
  final IntroLayout layout;
  final Animation<double> hour;

  /// Seconds since the start.
  final ValueNotifier<double> clock;
  final Animation<double> gust;
  final bool inFront;

  @override
  void paint(Canvas canvas, Size size) {
    layout.mirror(canvas);
    final now = WorldTime(
      layout,
      hour: hour.value,
      seconds: clock.value,
      gust: gust.value,
    );
    inFront
        ? world.paintFront(canvas, size, now)
        : world.paintLand(canvas, size, now);
  }

  @override
  bool shouldRepaint(WorldPainter old) =>
      old.world != world ||
      old.layout.size != layout.size ||
      old.layout.fromRight != layout.fromRight;
}
