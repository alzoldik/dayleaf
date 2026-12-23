import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/looks/art/shapes.dart';

const steel = Color(0xFFB9C3C7);
const steelLight = Color(0xFFDDE3E4);
const steelShade = Color(0xFF8A969B);
const iron = Color(0xFF2B3238);
const coal = Color(0xFF171B1F);
const orange = Color(0xFFF0641E);
const amber = Color(0xFFF5B51E);
const amberShade = Color(0xFFC78A0B);
const chalk = Color(0xFFF7F5EE);
const denim = Color(0xFF35526E);
const wood = Color(0xFFC98B4C);
const woodShade = Color(0xFF9A6238);

/// A wheel with [teeth], and with a [hole] as wide as it says.
Path gearShape(double radius, {int teeth = 9, double hole = 0}) {
  final points = <Offset>[];
  final half = pi / teeth;
  for (var i = 0; i < teeth; i++) {
    final way = i * 2 * half;
    for (final (r, turn) in const [
      (.77, -.57),
      (1.0, -.37),
      (1.0, .37),
      (.77, .57),
    ]) {
      points.add(Offset.fromDirection(way + turn * half, radius * r));
    }
  }
  final wheel = Path()..addPolygon(points, true);
  return hole == 0 ? wheel : without(wheel, oval(0, 0, hole, hole));
}

/// A spanner 76 units long, its jaws up.
final Path spannerShape = without(
  union([box(0, 2, 9.6, 52, 3), oval(0, -24, 25, 25), oval(0, 29, 19, 19)]),
  Path()
    ..addPath(box(0, -35, 9.6, 24, 1.5), Offset.zero)
    ..addPath(sided(6, 5.4), const Offset(0, 29)),
);

/// One raised stud of a steel floor, 14 long.
final Path stud = oval(0, 0, 14, 3.4);

/// Studs that point this way and that, over all of [area].
Path studs(Rect area, double step, {double size = 1}) {
  final all = Path();
  final across = [
    for (final angle in const [pi / 4, -pi / 4])
      moved(stud, Offset.zero, angle: angle, scale: size),
  ];
  for (var row = 0; row * step < area.height + step; row++) {
    for (var column = 0; column * step < area.width + step; column++) {
      all.addPath(
        across[(row + column) % 2],
        area.topLeft + Offset(column * step, row * step),
      );
    }
  }
  return all;
}

/// The head of a bolt with its shade and light. [turn] is how it was left.
void paintBolt(Canvas canvas, Offset at, double radius, double turn) {
  final hollow = sided(6, radius * .6, from: turn).shift(at);
  canvas
    ..drawCircle(
      at + Offset(0, radius * .23),
      radius * 1.03,
      fill(const Color(0x8C1E0F06)),
    )
    ..drawCircle(
      at,
      radius,
      Paint()
        ..shader = Gradient.linear(
          at - Offset(radius * .65, radius * .8),
          at + Offset(radius * .65, radius * .8),
          const [Color(0xFFF4F6F6), Color(0xFF7C878C)],
        ),
    )
    ..drawPath(hollow, fill(const Color(0xFF3A434A)))
    ..drawPath(
      hollow.shift(Offset(radius * .06, radius * .08)),
      pen(const Color(0x66FFFFFF), radius * .08),
    );
}
