import 'dart:math';

import 'package:flutter/painting.dart';

import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/workshop/plan_ink.dart';
import 'package:dayleaf/looks/workshop/shapes.dart';

const _light = Color(0xFFD5DBDC);
const _iron = Color(0xFFB4BEC2);
const _dark = Color(0xFF46515A);
const _glass = Color(0xFFBFD9E8);

/// A tube between two joints.
void _tube(PlanInk ink, Offset from, Offset to, [double width = 3]) => ink.line(
  lines([from.dx, from.dy, to.dx, to.dy]),
  _iron,
  max(width + 1.6, 3.4),
);

void _spokes(
  PlanInk ink,
  Offset at,
  double radius,
  int count, {
  double turn = .3,
}) {
  final spokes = Path();
  for (var i = 0; i < count; i++) {
    final from = at + Offset.fromDirection(i * 2 * pi / count, radius * .2);
    final to = at + Offset.fromDirection(i * 2 * pi / count + turn, radius);
    spokes
      ..moveTo(from.dx, from.dy)
      ..lineTo(to.dx, to.dy);
  }
  ink.thin(spokes, .6);
}

/// The plan of a motorbike, 130 long.
void drawMotorbikePlan(PlanInk ink) {
  const back = Offset(-35, 12), front = Offset(37, 12);
  for (final wheel in [back, front]) {
    ink
      ..thin(oval(wheel.dx, wheel.dy, 36, 36), 5)
      ..canvas.drawPath(oval(wheel.dx, wheel.dy, 26.8, 26.8), pen(_iron, 1.8));
    ink.thin(oval(wheel.dx, wheel.dy, 24.8, 24.8));
    _spokes(ink, wheel, 12.4, 12);
    ink
      ..thin(oval(wheel.dx, wheel.dy, 12.8, 12.8), 1)
      ..fill(oval(wheel.dx, wheel.dy, 6, 6), orange, 1.1);
  }
  _tube(ink, back, const Offset(-7, 8));
  _tube(ink, const Offset(23, -24), front, 3.4);
  _tube(ink, const Offset(22, -22), const Offset(-22, -18), 2.4);
  _tube(ink, const Offset(21, -20), const Offset(9, 14), 2.4);
  _tube(ink, const Offset(-10, -18), const Offset(-9, 12), 2.4);
  _tube(ink, const Offset(-27, -19), const Offset(-33, 4), 2.6);
  final spring = Path();
  for (var i = 0; i < 5; i++) {
    final at = Offset.lerp(
      const Offset(-28, -14),
      const Offset(-32, 0),
      i / 4,
    )!;
    spring.addPath(lines([-3.6, -1, 3.6, 1]), at);
  }
  Path leaning(Path path) => moved(path, const Offset(4, 0), angle: .18);
  final fins = Path();
  for (var i = 0; i < 5; i++) {
    fins.addPath(lines([-8.6, -14 + i * 3.2, 8.6, -14 + i * 3.2]), Offset.zero);
  }
  ink
    ..thin(spring, 1.3)
    ..fill(box(1, 8.5, 28, 17, 6), _iron)
    ..thin(oval(-4, 8.6, 10.8, 10.8), 1.6)
    ..thin(oval(8, 9.4, 6.8, 6.8), 1.6)
    ..fill(leaning(box(0, -7, 14, 18, 0)), _light)
    ..thin(leaning(fins), 1.2)
    // Exhaust.
    ..line(
      Path()
        ..moveTo(12, -10)
        ..cubicTo(22, -4, 18, 18, 6, 19)
        ..lineTo(-18, 19),
      _light,
      4.6,
    )
    ..fill(
      moved(box(-2, 0, 32, 7.2, 3), const Offset(-32, 18), angle: .06),
      _iron,
    )
    // Seat, tank and lights.
    ..fill(
      Path()
        ..moveTo(-6, -23)
        ..quadraticBezierTo(-20, -27, -32, -25)
        ..quadraticBezierTo(-41, -27, -45, -33)
        ..quadraticBezierTo(-49, -26, -40, -19)
        ..lineTo(-8, -17.4)
        ..close(),
      _dark,
    )
    ..fill(
      Path()
        ..moveTo(-6, -20)
        ..cubicTo(-8, -33, 4, -38, 15, -35)
        ..cubicTo(23, -33, 27, -27, 24, -21)
        ..quadraticBezierTo(8, -17, -6, -20)
        ..close(),
      orange,
      1.8,
    );
  ink.canvas.drawPath(
    curve(-3, -26, 8, -30, 23, -26),
    pen(const Color(0xFFF7F1E4), 2.6),
  );
  final arc = Path()
    ..addArc(Rect.fromCircle(center: front, radius: 22.4), -2.5, 1.35);
  ink
    ..thin(oval(6, -35.4, 3, 3), 1.4)
    ..thin(lines([22, -30, 27, -40]), 2.6)
    ..thin(lines([27, -40, 18, -41.4]), 4)
    ..fill(oval(33, -26, 13.2, 13.2), amber)
    ..fill(box(-48.5, -27.3, 5, 5.4, 1.4), const Color(0xFFD33F2B), 1.2)
    ..line(arc, orange, 3.4)
    ..thin(lines([-58, 32.4, 60, 32.4]), 1)
    ..axis(-35, -15, -35, 52)
    ..axis(37, -12, 37, 52)
    ..measure(-35, 45, 37, 45, '1420');
}

void drawBicycle(PlanInk ink) {
  const back = Offset(-31, 16), front = Offset(32, 16);
  const seat = Offset(-14, -26), head = Offset(20, -28), pedal = Offset(-4, 16);
  for (final wheel in [back, front]) {
    ink
      ..thin(oval(wheel.dx, wheel.dy, 45, 45), 3)
      ..thin(oval(wheel.dx, wheel.dy, 39, 39), .8);
    _spokes(ink, wheel, 19.4, 16, turn: .5);
    ink.fill(oval(wheel.dx, wheel.dy, 5, 5), _light, 1.1);
  }
  void tube(Offset a, Offset b) =>
      ink.line(lines([a.dx, a.dy, b.dx, b.dy]), orange, 4.6);
  tube(back, seat + const Offset(1, 4));
  tube(back, pedal);
  tube(seat, pedal);
  tube(seat + const Offset(.6, 3), head);
  tube(pedal, head + const Offset(1, 6));
  ink
    ..line(lines([18, -36, 22, -20, 32, 16]), _iron, 4.2)
    ..line(lines([-14, -26, -16, -34]), _iron, 3.6)
    ..fill(
      Path()
        ..moveTo(-28, -38)
        ..quadraticBezierTo(-16, -40, -4, -36)
        ..quadraticBezierTo(-14, -32, -24, -32)
        ..close(),
      _dark,
    )
    ..thin(
      Path()
        ..moveTo(17, -38)
        ..lineTo(28, -40)
        ..cubicTo(38, -40, 37, -28, 29, -29),
      2.6,
    )
    ..thin(lines([-31, 12.8, -4, 9]), 1)
    ..thin(lines([-31, 19, -4, 23]), 1)
    ..fill(oval(pedal.dx, pedal.dy, 15, 15), _light)
    ..thin(oval(pedal.dx, pedal.dy, 7, 7), 1)
    ..line(lines([-4, 16, 3, 27]), _iron, 3.4)
    ..thin(lines([-1, 28.4, 8, 28.4]), 2.6)
    ..axis(-31, -14, -31, 54)
    ..axis(32, -14, 32, 54)
    ..measure(-31, 48, 32, 48, '1015');
}

void drawClassicCar(PlanInk ink) {
  final body = Path()
    ..moveTo(-52, 14)
    ..quadraticBezierTo(-54, 2, -48, -3)
    ..lineTo(-31, -7)
    ..quadraticBezierTo(-24, -26, -10, -27)
    ..lineTo(8, -27)
    ..quadraticBezierTo(17, -25, 24, -9)
    ..lineTo(43, -6)
    ..quadraticBezierTo(52, -3, 53, 6)
    ..lineTo(53, 14)
    ..close();
  ink
    ..fill(body, orange, 1.8)
    ..fill(
      Path()
        ..moveTo(-25, -8)
        ..quadraticBezierTo(-19, -22, -10, -23)
        ..lineTo(-4, -23)
        ..lineTo(-4, -8)
        ..close(),
      _glass,
    )
    ..fill(
      Path()
        ..moveTo(0, -23)
        ..lineTo(7, -23)
        ..quadraticBezierTo(13, -21, 18, -8)
        ..lineTo(0, -8)
        ..close(),
      _glass,
    )
    ..thin(lines([-2, -24, -2, 12]), 1.1)
    ..thin(lines([20, -8, 18, 13]), 1.1)
    ..thin(lines([-27, -7, -25, 6]), 1.1)
    ..thin(lines([4, -3, 9, -3]), 1.8)
    ..thin(lines([-20, -3, -15, -3]), 1.8);
  ink.canvas.drawPath(
    lines([-50, 3.4, 52, 2]),
    pen(ink.sheet.isDark ? ink.ink : const Color(0xFFF7F1E4), 2.4),
  );
  ink
    ..fill(oval(48, -.4, 9, 10), amber)
    ..fill(box(-51, -.6, 5, 7, 1.6), const Color(0xFFD33F2B), 1.2)
    ..fill(box(52, 11.6, 13, 5, 2.4), _light)
    ..fill(box(-51, 11.6, 13, 5, 2.4), _light);
  for (final x in [-31.0, 32.0]) {
    ink
      ..fill(oval(x, 14, 27, 27), _dark, 1.8)
      ..fill(oval(x, 14, 15, 15), _light)
      ..thin(oval(x, 14, 6, 6), 1.2)
      ..axis(x, -6, x, 42);
    _spokes(ink, Offset(x, 14), 7, 6, turn: 0);
  }
  ink
    ..thin(lines([-62, 28, 62, 28]), 1)
    ..measure(-31, 37, 32, 37, '2400')
    ..measure(-52, -38, 53, -38, '3.98 m');
}

void drawJeep(PlanInk ink) {
  const olive = Color(0xFF8A9563);
  final body = lines([
    -46, 16, -46, -8, -36, -8, -34, -34, 8, -34, 16, -10, 42, -7, 47, -2, //
    47, 16,
  ], close: true);
  ink
    // The rack and what is on it.
    ..fill(box(-21, -44, 26, 9, 3), wood)
    ..fill(box(2, -43, 15, 7, 2), orange)
    ..thin(lines([-37, -38, 11, -38]), 2)
    ..thin(lines([-32, -38, -32, -34]), 1.4)
    ..thin(lines([4, -38, 4, -34]), 1.4)
    // The spare wheel.
    ..fill(box(-50, 0, 9, 25, 3), _dark)
    ..fill(body, olive, 1.8)
    ..fill(box(-23, -21, 16, 17, 2), _glass)
    ..fill(lines([-9, -29, 5, -29, 11, -12, -9, -12], close: true), _glass)
    ..thin(lines([-12, -33, -12, 14]), 1.1)
    ..thin(lines([13, -9, 13, 14]), 1.1)
    ..thin(lines([-46, 2, 46, 2]), 1.1)
    ..thin(lines([-6, -5, -1, -5]), 1.8)
    ..fill(oval(44, -1, 8, 9), amber)
    ..fill(box(50, 13, 9, 7, 1.6), _dark)
    ..fill(
      star(5, 6.4, 2.7).shift(const Offset(-29, 9)),
      const Color(0xFFF7F1E4),
      1,
    );
  for (final x in [-27.0, 29.0]) {
    ink
      ..fill(
        Path()
          ..moveTo(x - 19, 17)
          ..quadraticBezierTo(x - 17, -1, x, -1)
          ..quadraticBezierTo(x + 17, -1, x + 19, 17)
          ..close(),
        _dark,
        1.4,
      )
      ..fill(
        gearShape(16.4, teeth: 18).shift(Offset(x, 18)),
        const Color(0xFF39424A),
        1.6,
      )
      ..fill(oval(x, 18, 15, 15), _light)
      ..thin(oval(x, 18, 6, 6), 1.2);
  }
  ink
    ..thin(
      Path()
        ..moveTo(-60, 36)
        ..lineTo(-14, 36)
        ..quadraticBezierTo(-6, 30, 2, 36)
        ..lineTo(60, 36),
      1.1,
    )
    ..measure(-27, 47, 29, 47, '4 x 4');
}

void drawTyre(PlanInk ink) {
  ink
    ..fill(
      gearShape(45, teeth: 30).shift(const Offset(0, 4)),
      const Color(0xFF39424A),
      1.6,
    )
    ..fill(oval(0, 4, 74, 74), _dark, 1.1)
    ..fill(oval(0, 4, 54, 54), _light, 1.6)
    ..thin(oval(0, 4, 47, 47), .8);
  for (var i = 0; i < 5; i++) {
    final way = i * 2 * pi / 5 - pi / 2;
    final window = moved(
      Path()
        ..moveTo(-6.4, -21)
        ..quadraticBezierTo(0, -24, 6.4, -21)
        ..lineTo(2.6, -10)
        ..lineTo(-2.6, -10)
        ..close(),
      const Offset(0, 4),
      angle: way + pi / 2 + pi / 5,
    );
    final nut = const Offset(0, 4) + Offset.fromDirection(way, 6.6);
    ink
      ..fill(window, _dark, 1.2)
      ..fill(oval(nut.dx, nut.dy, 3.4, 3.4), orange, 1);
  }
  ink
    ..thin(oval(0, 4, 5, 5), 1.2)
    ..axis(-56, 4, 56, 4)
    ..axis(0, -52, 0, 60)
    ..measure(-45, -56, 45, -56, '235/75');
}

/// From above.
void drawPlane(PlanInk ink) {
  final wing = Path()
    ..moveTo(0, -20)
    ..lineTo(47, -15)
    ..quadraticBezierTo(53, -9, 46, -4)
    ..lineTo(0, 0)
    ..close();
  final tail = Path()
    ..moveTo(0, 34)
    ..lineTo(18, 37)
    ..quadraticBezierTo(21, 41, 17, 44)
    ..lineTo(0, 45)
    ..close();
  final body = Path()
    ..moveTo(0, -44)
    ..cubicTo(9, -42, 9, -24, 8, -8)
    ..cubicTo(7, 14, 4, 34, 0, 50)
    ..cubicTo(-4, 34, -7, 14, -8, -8)
    ..cubicTo(-9, -24, -9, -42, 0, -44)
    ..close();
  ink
    ..fill(both(wing), orange, 1.7)
    ..thin(both(lines([12, -4, 45, -7.6])), .9)
    ..thin(both(lines([28, -17, 28, -2.4])), .9)
    ..fill(both(tail), orange, 1.5)
    ..fill(
      both(star(5, 6, 2.5).shift(const Offset(37, -9.6))),
      const Color(0xFFF7F1E4),
      1,
    )
    ..fill(body, _light, 1.8)
    ..fill(
      Path()
        ..moveTo(-5, -21)
        ..quadraticBezierTo(0, -27, 5, -21)
        ..lineTo(4.4, -5)
        ..quadraticBezierTo(0, -2, -4.4, -5)
        ..close(),
      _glass,
      1.3,
    )
    ..thin(lines([-5, -13, 5, -13]), 1)
    ..thin(lines([0, 28, 0, 49]), 1.8)
    ..fill(box(0, -47, 44, 3.4, 1.7), wood, 1.1)
    ..fill(oval(0, -47, 7, 8), _dark, 1.2)
    ..axis(0, -60, 0, 60)
    ..measure(-51, -60, 51, -60, '9.4 m');
}

void drawPropeller(PlanInk ink) {
  final blade = Path()
    ..moveTo(-3, -7)
    ..cubicTo(-10, -22, -9, -43, -3, -51)
    ..quadraticBezierTo(4, -53, 6, -43)
    ..cubicTo(9, -26, 5, -16, 3, -7)
    ..close();
  final cylinder = union([box(0, -23, 13, 17, 1), box(0, -33, 9, 5, 1)]);
  for (var i = 0; i < 9; i++) {
    final angle = i * 2 * pi / 9;
    final fins = Path();
    for (var y = -29.0; y < -15; y += 3.4) {
      fins.addPath(lines([-6.4, y, 6.4, y]), Offset.zero);
    }
    ink
      ..fill(moved(cylinder, Offset.zero, angle: angle), _iron, 1.2)
      ..thin(moved(fins, Offset.zero, angle: angle), .7);
  }
  ink
    ..fill(oval(0, 0, 32, 32), _light, 1.6)
    ..thin(oval(0, 0, 24, 24));
  for (var i = 0; i < 3; i++) {
    final angle = i * 2 * pi / 3 + .4;
    ink
      ..fill(moved(blade, Offset.zero, angle: angle), wood, 1.6)
      ..fill(
        moved(within(blade, box(0, -50, 30, 11, 0)), Offset.zero, angle: angle),
        amber,
        1.2,
      )
      ..thin(
        moved(curve(-3, -14, -5, -26, -2, -38), Offset.zero, angle: angle),
      );
  }
  ink
    ..fill(oval(0, 0, 17, 17), orange, 1.6)
    ..fill(oval(0, 0, 6, 6), _dark, 1.2)
    ..axis(-60, 0, 60, 0)
    ..axis(0, -58, 0, 58);
}
