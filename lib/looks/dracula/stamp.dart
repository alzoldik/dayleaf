import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/dracula/shapes.dart';

/// Red wax with a bat pressed into it.
void paintWaxSeal(Canvas canvas, double press) {
  final shown = min(1.0, press * 1.4);
  if (shown < 1) {
    canvas.saveLayer(
      Rect.fromCircle(center: Offset.zero, radius: 48),
      Paint()..color = Color.fromRGBO(255, 255, 255, shown),
    );
  }
  const deep = Color(0xFF3A0510);
  const inside = Rect.fromLTRB(-19.2, -19.2, 19.2, 19.2);
  canvas
    ..drawPath(
      _wax.shift(const Offset(0, 2.4)),
      Paint()
        ..color = const Color(0x80000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4),
    )
    ..drawPath(
      _wax,
      Paint()
        ..shader = Gradient.radial(
          const Offset(-9, -11),
          46,
          const [Color(0xFFE8405A), Color(0xFFB01C33), Color(0xFF7A0F20)],
          const [0, .5, 1],
        ),
    )
    ..drawCircle(const Offset(0, 1), 19.6, fill(deep.withValues(alpha: .3)))
    ..drawCircle(Offset.zero, 19.2, fill(const Color(0xFFA81A30)))
    ..drawArc(inside, .3, 2.3, false, pen(const Color(0x80FF9AA8), 1.2))
    ..drawArc(inside, 3.5, 2.2, false, pen(deep.withValues(alpha: .6), 1.4))
    ..drawPath(
      _bat.shift(const Offset(-.6, -.9)),
      fill(deep.withValues(alpha: .7)),
    )
    ..drawPath(_bat.shift(const Offset(.5, .8)), fill(const Color(0xFFF27A8B)))
    ..drawPath(_bat, fill(const Color(0xFFC9263F)))
    ..drawPath(
      curve(-21, -10, -15, -21, -3, -23.4),
      pen(const Color(0x99FFE3E7), 3),
    );
  if (shown < 1) canvas.restore();
}

final _bat = moved(batShape, const Offset(0, 1), scale: .82);

/// A round drop that ran a little.
final Path _wax = () {
  final edge = Path();
  const steps = 72;
  for (var i = 0; i < steps; i++) {
    final a = i * 2 * pi / steps;
    final r =
        28 + 1.7 * sin(a * 3 + .7) + 1.3 * sin(a * 5 + 2) + .8 * sin(a * 8);
    final at = Offset.fromDirection(a, r);
    i == 0 ? edge.moveTo(at.dx, at.dy) : edge.lineTo(at.dx, at.dy);
  }
  final drip = Path()
    ..moveTo(8, 24)
    ..cubicTo(9, 32, 10, 38, 14, 38)
    ..cubicTo(18.6, 38, 18, 30, 17, 20)
    ..close();
  return union([edge..close(), drip]);
}();
