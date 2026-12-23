import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/oldtime/shapes.dart';

const _middle = Offset(3, -9);
const _radius = 28.0;

/// A paper kite with a tail of bows, as children fly them over the roofs.
void paintKite(Canvas canvas, double width, double seconds, double flying) {
  final corners = [
    for (var i = 0; i < 6; i++)
      _middle + Offset.fromDirection(i * pi / 3 - pi / 2 + .12, _radius),
  ];
  final outline = Path()..addPolygon(corners, true);

  // The tail hangs from the lowest corner and waves behind it.
  Offset on(double t) =>
      corners[3] +
      Offset(-38 * t, 9 * t + 4 * t * t) +
      const Offset(.5, -.9) *
          ((3.4 + 4 * flying) * t * sin(seconds * 3 + flying * 1.4 - t * 8));
  final tail = Path()..moveTo(corners[3].dx, corners[3].dy);
  for (var t = .1; t < 1.01; t += .1) {
    final at = on(t);
    tail.lineTo(at.dx, at.dy);
  }
  final bows = [
    for (final (t, color) in const [(.34, brick), (.66, mustard), (.98, teal)])
      (
        both(lines([.6, 0, 6.2, -4, 6.2, 4], close: true)),
        on(t),
        (on(min(1, t + .02)) - on(t - .06)).direction + pi / 2,
        color,
      ),
  ];

  // Fringes on the two sides that point down.
  final fringe = Path();
  for (final (from, to) in [
    (corners[2], corners[3]),
    (corners[3], corners[4]),
  ]) {
    final out = (from + to) / 2 - _middle;
    final way = out / out.distance;
    for (var i = 1; i < 8; i++) {
      final at = Offset.lerp(from, to, i / 8)!;
      final end = at + way * (4.6 + sin(seconds * 5 + i) * .8);
      fringe
        ..moveTo(at.dx, at.dy)
        ..lineTo(end.dx, end.dy);
    }
  }

  canvas
    ..save()
    ..scale(width / 80)
    ..drawPath(fringe, pen(cream, 4))
    ..drawPath(tail, pen(cream, 4.6))
    ..drawPath(outline, pen(cream, 5.4));
  for (final (bow, at, angle, _) in bows) {
    canvas.drawPath(moved(bow, at, angle: angle), pen(cream, 4.4));
  }
  canvas
    ..drawPath(fringe, pen(brick, 1.6))
    ..drawPath(tail, pen(coffee, 1.7));
  for (final (bow, at, angle, color) in bows) {
    final shape = moved(bow, at, angle: angle);
    canvas
      ..drawPath(shape, fill(color))
      ..drawPath(shape, pen(coffee, 1.3));
  }
  const colors = [brick, cream, teal, mustard, cream, teal];
  for (var i = 0; i < 6; i++) {
    canvas.drawPath(
      Path()..addPolygon([_middle, corners[i], corners[(i + 1) % 6]], true),
      fill(colors[i]),
    );
  }
  final sticks = Path();
  for (var i = 0; i < 3; i++) {
    sticks
      ..moveTo(corners[i].dx, corners[i].dy)
      ..lineTo(corners[i + 3].dx, corners[i + 3].dy);
  }
  canvas
    ..drawPath(sticks, pen(walnut, 1.9))
    ..drawPath(outline, pen(coffee, 1.8))
    ..drawPath(tentStar(10).shift(_middle), fill(cream))
    ..drawPath(tentStar(10).shift(_middle), pen(coffee, 1.3))
    ..drawPath(tentStar(5.4).shift(_middle), fill(poster))
    ..drawPath(lines([-9, -26, -14, -18]), pen(const Color(0x8CFFFFFF), 2.2))
    ..restore();
}
