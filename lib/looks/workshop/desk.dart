import 'dart:ui';

import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/workshop/shapes.dart';

/// The steel floor of a garage.
void paintSteelFloor(Canvas canvas, Size size) {
  final all = Offset.zero & size;
  final raised = studs(all, 22);
  canvas
    ..drawRect(
      all,
      Paint()
        ..shader = Gradient.linear(all.topLeft, all.bottomRight, const [
          Color(0xFF353B40),
          Color(0xFF23272B),
        ]),
    )
    ..drawPath(raised.shift(const Offset(.7, 1)), fill(const Color(0x2B000000)))
    ..drawPath(raised, fill(const Color(0x12FFFFFF)));
}
