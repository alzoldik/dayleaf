import 'dart:math';

import 'package:flutter/painting.dart';

import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/workshop/plan_ink.dart';
import 'package:dayleaf/looks/workshop/shapes.dart';
import 'package:dayleaf/looks/workshop/stickers.dart';

const _light = Color(0xFFD5DBDC);
const _iron = Color(0xFFB4BEC2);
const _dark = Color(0xFF46515A);

void drawSpannerPlan(PlanInk ink) {
  Path turned(Path path) => moved(path, Offset.zero, angle: .3);
  final tool = without(
    union([
      box(0, 2, 12, 74, 3),
      oval(0, -38, 32, 32),
      oval(0, 42, 25.2, 25.2),
    ]),
    Path()
      ..addRect(const Rect.fromLTRB(-6.4, -58, 6.4, -37))
      ..addPath(sided(6, 7), const Offset(0, 42)),
  );
  // The nut it was made for.
  const nut = Offset(38, -20);
  ink
    ..fill(turned(tool), _iron, 1.7)
    ..thin(turned(box(0, 3, 5, 42, 2.5)), 1)
    ..axis(19, -62, -19, 62)
    ..fill(
      without(sided(6, 12, from: .2), oval(0, 0, 11.6, 11.6)).shift(nut),
      orange,
      1.6,
    )
    ..thin(oval(nut.dx, nut.dy, 17.2, 17.2), .7)
    ..measure(-34, -44, -34, 34, 'M12');
}

void drawPiston(PlanInk ink) {
  final head = Path()
    ..moveTo(-26, -22)
    ..lineTo(-26, -50)
    ..quadraticBezierTo(0, -58, 26, -50)
    ..lineTo(26, -22)
    ..quadraticBezierTo(18, -18, 14, -22)
    ..lineTo(-14, -22)
    ..quadraticBezierTo(-18, -18, -26, -22)
    ..close();
  final rod = union([
    lines([-6, -26, 6, -26, 10, 26, -10, 26], close: true),
    oval(0, 36, 37, 37),
  ]);
  ink
    ..fill(without(rod, oval(0, 36, 20, 20)), _iron)
    ..thin(lines([-2.6, -18, -4, 14, 4, 14, 2.6, -18], close: true), 1)
    ..thin(oval(0, 36, 25, 25))
    ..fill(box(-18, 36, 9, 8, 1.4), orange)
    ..fill(box(18, 36, 9, 8, 1.4), orange)
    ..fill(head, _light, 1.7);
  for (final y in [-46.0, -40.0, -34.0]) {
    ink.fill(box(0, y, 54, 3.2, 1.2), y == -34 ? orange : _dark, 1);
  }
  ink
    ..fill(oval(0, -27, 12, 12), _iron)
    ..thin(oval(0, -27, 6, 6), 1)
    ..axis(0, -66, 0, 64)
    ..axis(-34, 36, 34, 36)
    ..measure(-26, -66, 26, -66, '84');
}

void drawHelmetPlan(PlanInk ink) {
  ink
    ..sticker(drawHelmet, -2, -2, 1.16)
    ..measure(-38, 44, 41, 44, '58 cm')
    ..axis(-2, -50, -2, 40);
}

void drawToolbox(PlanInk ink) {
  // What looks out of it.
  ink
    ..fill(
      moved(box(0, 0, 8, 46, 2), const Offset(-28, -22), angle: -.16),
      wood,
    )
    ..fill(
      moved(
        union([
          box(2, -22, 30, 12, 3),
          lines([-24, -24, -12, -28, -12, -16], close: true),
        ]),
        const Offset(-28, -22),
        angle: -.16,
      ),
      _iron,
    )
    ..fill(
      moved(box(0, -8, 4.6, 34, 1), const Offset(4, -24), angle: .1),
      _light,
    )
    ..fill(moved(box(0, -26, 9, 8, 1), const Offset(4, -22), angle: .1), _light)
    ..fill(
      moved(box(0, -18, 11, 28, 5), const Offset(27, -16), angle: .22),
      orange,
    )
    ..thin(
      moved(lines([-2, -28, -2, -8]), const Offset(27, -16), angle: .22),
      1,
    )
    ..thin(moved(lines([2, -28, 2, -8]), const Offset(27, -16), angle: .22), 1);
  final chest = lines([-46, -8, 46, -8, 42, 40, -42, 40], close: true);
  ink
    ..fill(chest, const Color(0xFFD9480F), 1.7)
    ..fill(box(0, -9, 98, 11, 2), orange, 1.6)
    ..thin(lines([-43.6, 16, 43.6, 16]), 1.1)
    ..fill(box(-24, 0, 11, 14, 2), _light)
    ..fill(box(24, 0, 11, 14, 2), _light)
    ..thin(lines([-24, -3, -24, 3]), 1.2)
    ..thin(lines([24, -3, 24, 3]), 1.2)
    ..line(
      Path()
        ..moveTo(-15, 21)
        ..quadraticBezierTo(-15, 32, -8, 32)
        ..lineTo(8, 32)
        ..quadraticBezierTo(15, 32, 15, 21),
      _iron,
      4.4,
    )
    ..measure(-44, 52, 44, 52, '400');
}

void drawGears(PlanInk ink) {
  void wheel(Offset at, double radius, int teeth, double turn, Color color) {
    final shape = moved(
      gearShape(radius, teeth: teeth, hole: radius * .34),
      at,
      angle: turn,
    );
    ink
      ..fill(shape, color, 1.6)
      ..thin(oval(at.dx, at.dy, radius * 1.3, radius * 1.3), .9)
      ..axis(at.dx - radius - 7, at.dy, at.dx + radius + 7, at.dy)
      ..axis(at.dx, at.dy - radius - 7, at.dx, at.dy + radius + 7);
    for (var i = 0; i < 5; i++) {
      final hole =
          at + Offset.fromDirection(turn + i * 2 * pi / 5, radius * .43);
      ink.thin(oval(hole.dx, hole.dy, radius * .17, radius * .17), 1);
    }
  }

  wheel(const Offset(-14, 14), 31, 14, .05, _iron);
  wheel(const Offset(24, -21), 21.5, 10, .1, orange);
  wheel(const Offset(-24, -31), 14.4, 7, .3, amber);
  ink.measure(-45, 54, 17, 54, '62');
}

void drawDrill(PlanInk ink) {
  Path turned(Path path) => moved(path, Offset.zero, angle: -.08);
  final body = Path()
    ..moveTo(-34, -36)
    ..quadraticBezierTo(-38, -14, -30, -11)
    ..lineTo(18, -11)
    ..lineTo(24, -16)
    ..lineTo(24, -32)
    ..lineTo(18, -37)
    ..close();
  final grip = lines([-24, -12, -4, -12, -9, 28, -29, 28], close: true);
  ink
    ..fill(
      turned(lines([42, -25.6, 60, -24, 42, -22.4], close: true)),
      _light,
      1.2,
    )
    ..thin(turned(lines([46, -25, 49, -23])))
    ..thin(turned(lines([51, -24.6, 54, -23.2])))
    ..fill(
      turned(
        lines([
          24,
          -31,
          38,
          -29,
          43,
          -26,
          43,
          -22,
          38,
          -19,
          24,
          -17,
        ], close: true),
      ),
      _dark,
    )
    ..thin(turned(lines([29, -30, 29, -18])), 1)
    ..thin(turned(lines([34, -29.4, 34, -18.6])), 1)
    ..fill(turned(grip), _dark, 1.6)
    ..fill(turned(box(-3, -4, 8, 11, 3)), orange)
    ..fill(turned(body), orange, 1.7)
    ..fill(turned(box(20, -24, 6, 25, 1)), _dark)
    ..fill(turned(box(-20, 34, 36, 14, 3)), _iron, 1.6)
    ..fill(turned(box(-20, 34, 14, 6, 1)), amber);
  final vents = Path();
  for (var x = -30.0; x < -14; x += 4.4) {
    vents.addPath(lines([x, -31, x - 1, -18]), Offset.zero);
  }
  for (var y = 0.0; y < 24; y += 5) {
    vents.addPath(lines([-22 - y * .1, y, -14 - y * .1, y]), Offset.zero);
  }
  ink
    ..thin(turned(vents), 1.3)
    ..axis(-46, -20.6, 66, -29)
    ..measure(-46, 50, 60, 50, '215');
}

void drawScrews(PlanInk ink) {
  void screw(double x, double top, double length, {bool hex = false}) {
    final low = top + length;
    final thread = Path();
    for (var y = top + length * .3; y < low - 5; y += 4) {
      thread.addPath(lines([x - 5.4, y + 2, x + 5.4, y]), Offset.zero);
    }
    ink
      ..fill(
        lines([
          x - 4, top, x + 4, top, x + 4, low - 7, x, low, x - 4, low - 7, //
        ], close: true),
        _light,
      )
      ..thin(thread, 1.4);
    if (hex) {
      ink
        ..fill(box(x, top - 4, 21, 10, 1.6), _iron)
        ..thin(lines([x - 4.4, top - 9, x - 4.4, top + 1]), 1)
        ..thin(lines([x + 4.4, top - 9, x + 4.4, top + 1]), 1);
    } else {
      ink.fill(
        Path()
          ..moveTo(x - 11, top)
          ..quadraticBezierTo(x, top - 15, x + 11, top)
          ..close(),
        orange,
      );
    }
    ink.axis(x, top - 17, x, low + 8);
  }

  screw(-30, -30, 74, hex: true);
  screw(-2, -34, 58);
  screw(20, -30, 40, hex: true);
  // A nut and a washer from above.
  const nut = Offset(34, 40), ring = Offset(8, 46);
  ink
    ..fill(
      without(sided(6, 12, from: .3), oval(0, 0, 11, 11)).shift(nut),
      amber,
    )
    ..thin(oval(nut.dx, nut.dy, 18, 18), .7)
    ..fill(without(oval(0, 0, 21, 21), oval(0, 0, 9, 9)).shift(ring), _iron)
    ..measure(-47, -30, -47, 44, '74');
}

void drawHammerAndSaw(PlanInk ink) {
  Path hammer(Path path) => moved(path, const Offset(-4, 0), angle: .62);
  Path saw(Path path) => moved(path, const Offset(4, 2), angle: -.62);
  final blade = Path()
    ..moveTo(-15, 22)
    ..lineTo(-6, -58)
    ..lineTo(6, -58)
    ..lineTo(15, 22);
  final teeth = Path()..moveTo(6, -58);
  for (var i = 0; i < 16; i++) {
    final y = -58 + i * 5.0, x = 6 + 9 * (i * 5) / 80;
    teeth
      ..lineTo(x + 3.6, y + 2.6)
      ..lineTo(x + .5, y + 5);
  }
  ink
    ..fill(saw(blade..close()), _light, 1.5)
    ..thin(saw(teeth), 1.4)
    ..fill(
      saw(
        without(
          Path()
            ..moveTo(-17, 20)
            ..lineTo(17, 20)
            ..quadraticBezierTo(23, 36, 15, 54)
            ..quadraticBezierTo(2, 60, -12, 53)
            ..quadraticBezierTo(-20, 38, -17, 20)
            ..close(),
          box(0, 39, 18, 13, 6),
        ),
      ),
      wood,
      1.6,
    )
    ..thin(saw(oval(-9, 26, 3.4, 3.4)), 1)
    ..thin(saw(oval(9, 26, 3.4, 3.4)), 1)
    ..fill(hammer(box(0, 14, 9, 88, 3)), wood, 1.6)
    ..fill(hammer(box(0, 42, 11, 30, 4)), orange)
    ..thin(hammer(lines([-1.6, -20, -1.6, 24])), .9)
    ..fill(
      hammer(
        Path()
          ..moveTo(9, -48)
          ..lineTo(23, -49)
          ..lineTo(23, -32)
          ..lineTo(9, -33)
          ..lineTo(9, -30)
          ..lineTo(-9, -30)
          ..quadraticBezierTo(-18, -31, -29, -20)
          ..quadraticBezierTo(-26, -40, -9, -50)
          ..lineTo(9, -51)
          ..close(),
      ),
      _dark,
      1.7,
    )
    ..thin(hammer(lines([-8, -49, -8, -31])), 1);
}

/// What the saw and the hammer are out for.
void drawStool(PlanInk ink) {
  const pale = Color(0xFFE3B77E);
  Offset at(double x, double y, double z) =>
      Offset((x - y) * .86, (x + y) * .46 - z);
  Path side(List<(double, double, double)> points) =>
      Path()..addPolygon([for (final (x, y, z) in points) at(x, y, z)], true);

  // A post stands between the two sides of it that are seen.
  void post(double x, double y, double low, double high) => ink
    ..fill(
      side([
        (x, y + 7, low),
        (x + 7, y + 7, low),
        (x + 7, y + 7, high),
        (x, y + 7, high),
      ]),
      wood,
    )
    ..fill(
      side([
        (x + 7, y, low),
        (x + 7, y + 7, low),
        (x + 7, y + 7, high),
        (x + 7, y, high),
      ]),
      woodShade,
    );

  const wide = 27.0, low = -32.0, high = 30.0;
  post(-wide, -wide, low, high);
  post(wide - 7, -wide, low, high);
  post(-wide, wide - 7, low, high);
  // The rails that hold the feet.
  ink
    ..fill(
      side(const [(-20, 25, -14), (20, 25, -14), (20, 25, -8), (-20, 25, -8)]),
      orange,
      1.3,
    )
    ..fill(
      side(const [(25, -20, -5), (25, 20, -5), (25, 20, 1), (25, -20, 1)]),
      orange,
      1.3,
    );
  post(wide - 7, wide - 7, low, high);
  const over = 31.0, top = 38.0;
  ink
    ..fill(
      side(const [
        (-over, over, high),
        (over, over, high),
        (over, over, top),
        (-over, over, top),
      ]),
      wood,
      1.6,
    )
    ..fill(
      side(const [
        (over, -over, high),
        (over, over, high),
        (over, over, top),
        (over, -over, top),
      ]),
      woodShade,
      1.6,
    )
    ..fill(
      side(const [
        (-over, -over, top),
        (over, -over, top),
        (over, over, top),
        (-over, over, top),
      ]),
      pale,
      1.7,
    );
  final joints = Path();
  for (final y in [-10.4, 10.4]) {
    final a = at(-over, y, top), b = at(over, y, top);
    joints
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy);
  }
  final grain = Path();
  for (final (y, from, to) in const [
    (-21.0, -22.0, 12.0),
    (1.0, -8.0, 24.0),
    (21.0, -24.0, 4.0),
  ]) {
    final a = at(from, y, top), b = at(to, y, top);
    final c = at((from + to) / 2, y + 4, top);
    grain
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(c.dx, c.dy, b.dx, b.dy);
  }
  ink
    ..thin(joints, 1.2)
    ..thin(grain, .8)
    ..measure(-61, -38, -61, 32, '450');
}

void drawStopwatch(PlanInk ink) {
  const middle = Offset(0, 6);
  ink
    ..fill(box(0, -42, 11, 13, 2), _dark)
    ..fill(box(0, -49, 17, 8, 3), orange)
    ..fill(moved(box(0, -46, 8, 11, 2), middle, angle: .78), _dark)
    ..fill(moved(box(0, -46, 8, 11, 2), middle, angle: -.78), _dark)
    ..fill(oval(0, 6, 88, 88), _iron, 1.8)
    ..fill(oval(0, 6, 74, 74), const Color(0xFFF7F6F1), 1.2);
  final long = Path(), short = Path();
  for (var i = 0; i < 60; i++) {
    final way = Offset.fromDirection(i * pi / 30);
    final from = middle + way * (i % 5 == 0 ? 29 : 32.6),
        to = middle + way * 35;
    (i % 5 == 0 ? long : short)
      ..moveTo(from.dx, from.dy)
      ..lineTo(to.dx, to.dy);
  }
  for (final at in const [Offset(-13, 13), Offset(13, 13)]) {
    ink.thin(oval(at.dx, at.dy, 19, 19), 1);
  }
  ink
    ..thin(long, 1.8)
    ..thin(short, .7)
    ..thin(lines([-13, 13, -13, 7]), 1.4)
    ..thin(lines([13, 13, 18, 16]), 1.4)
    // How long it has been.
    ..tint(
      Path()
        ..moveTo(0, 6)
        ..lineTo(0, -20)
        ..arcTo(
          Rect.fromCircle(center: middle, radius: 26),
          -pi / 2,
          1.15,
          false,
        )
        ..close(),
      amber.withValues(alpha: .6),
    )
    ..fill(
      moved(lines([-1.8, 8, 0, -31, 1.8, 8], close: true), middle, angle: 1.15),
      orange,
      1,
    )
    ..fill(oval(0, 6, 7, 7), _dark, 1.2)
    ..axis(-54, 6, 54, 6);
}

void drawCaliper(PlanInk ink) {
  Path turned(Path path) => moved(path, const Offset(0, 0), angle: -.2);
  final beam = union([
    box(8, -8, 100, 13, 1),
    lines([-42, -14, -28, -14, -28, -2, -34, 34, -40, 34, -42, 0], close: true),
    lines([-42, -14, -34, -14, -34, -30, -40, -18], close: true),
  ]);
  final slide = union([
    box(0, -8, 32, 21, 2),
    lines([-16, -2, -6, -2, -8, 14, -14, 34, -20, 34, -16, 0], close: true),
    lines([-14, -16, -6, -16, -6, -20, -14, -30], close: true),
  ]);
  final marks = Path();
  for (var i = 0; i < 24; i++) {
    final x = -26 + i * 3.4;
    if (x < 17 && x > -17) continue;
    marks.addPath(lines([x, -14, x, i % 5 == 0 ? -7 : -10.4]), Offset.zero);
  }
  ink
    ..fill(turned(beam), _light, 1.6)
    ..thin(turned(marks), .9)
    ..fill(turned(slide), _iron, 1.6)
    ..fill(turned(box(1, -8, 21, 10, 1.4)), const Color(0xFFF7F6F1), 1)
    ..thin(turned(lines([-6, -5, -6, -9])))
    ..thin(turned(lines([-2, -5, -2, -11])))
    ..thin(turned(lines([2, -5, 2, -9])))
    ..thin(turned(lines([6, -5, 6, -11])))
    ..fill(turned(oval(6, 6, 9, 9)), orange)
    // What is being measured.
    ..fill(turned(oval(-27, 26, 15, 15)), amber)
    ..thin(turned(oval(-27, 26, 6, 6)), 1)
    ..measure(-38, 53, -4, 46, '14.98');
}
