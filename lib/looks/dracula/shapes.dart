import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/looks/art/shapes.dart';

const bone = Color(0xFFF7EDD9);
const blood = Color(0xFFC91F37);
const bright = Color(0xFFEF4A5F);
const night = Color(0xFF2A2242);
const violet = Color(0xFF55457F);
const vein = Color(0xFF8E79C4);
const gold = Color(0xFFDDA63F);
const deepGold = Color(0xFFA97722);
const flame = Color(0xFFFFCB57);
const moonlight = Color(0xFFF6E3B4);

/// A bat with its wings out, 40 units wide.
final Path batShape = both(
  Path()
    ..moveTo(0, -3.6)
    ..lineTo(1.7, -7.8)
    ..lineTo(3.6, -3.2)
    ..cubicTo(7, -3.8, 9.2, -6.8, 10.4, -10.4)
    ..quadraticBezierTo(16, -9.6, 20, -2.4)
    ..quadraticBezierTo(16.2, -3.6, 14, 1.4)
    ..quadraticBezierTo(10.6, -1.4, 8, 3.8)
    ..quadraticBezierTo(5, 1.6, 2.9, 5.4)
    ..lineTo(0, 9)
    ..close(),
);

/// Threads from one corner, [spread] wide, with arcs that sag between them.
Path webShape(
  Offset corner,
  double radius,
  double from,
  double spread, {
  int threads = 6,
  int rings = 4,
}) {
  final path = Path();
  Offset at(double thread, double r) =>
      corner + Offset.fromDirection(from + spread * thread / (threads - 1), r);
  for (var i = 0; i < threads; i++) {
    final end = at(i.toDouble(), radius);
    path
      ..moveTo(corner.dx, corner.dy)
      ..lineTo(end.dx, end.dy);
  }
  for (var ring = 1; ring <= rings; ring++) {
    final r = radius * (ring / (rings + .4));
    for (var i = 0; i + 1 < threads; i++) {
      final a = at(i.toDouble(), r);
      final b = at(i + 1, r);
      final low = at(i + .5, r * .84);
      path
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(low.dx, low.dy, b.dx, b.dy);
    }
  }
  return path;
}

/// A thorny stem that swings along [from] to [to], as a line and its thorns.
({Path stem, Path thorns}) vine(
  double from,
  double to,
  double y,
  double height, {
  double wave = 26,
}) {
  final stem = Path()..moveTo(from, y);
  final thorns = Path();
  for (var x = from; x < to; x += 2) {
    stem.lineTo(x + 2, y + height * sin((x + 2 - from) / wave * pi));
  }
  var up = true;
  for (var x = from + 5; x < to; x += 7.4) {
    final angle = atan(height * pi / wave * cos((x - from) / wave * pi));
    final at = Offset(x, y + height * sin((x - from) / wave * pi));
    thorns.addPath(
      moved(
        lines(
          up ? [-1.7, 0, .8, -4.6, 1.7, 0] : [-1.7, 0, .8, 4.6, 1.7, 0],
          close: true,
        ),
        at,
        angle: angle,
      ),
      Offset.zero,
    );
    up = !up;
  }
  return (stem: stem, thorns: thorns);
}
