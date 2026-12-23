import 'package:flutter/painting.dart';

import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/workshop/plan_ink.dart';
import 'package:dayleaf/looks/workshop/shapes.dart';
import 'package:dayleaf/looks/workshop/stickers.dart';

const _light = Color(0xFFD5DBDC);
const _iron = Color(0xFFB4BEC2);
const _dark = Color(0xFF46515A);
const _green = Color(0xFF7E8C5A);

/// A tent, a fire and the axe for its wood.
void drawCamp(PlanInk ink) {
  void pine(double x, double low, double size) {
    ink.fill(box(x, low - 4 * size, 4 * size, 10 * size, 0), wood, 1.1);
    for (final (y, wide) in [(-8.0, 15.0), (-20.0, 12.0), (-31.0, 8.6)]) {
      ink.fill(
        lines([
          x - wide * size, low + y * size, x, low + (y - 19) * size, //
          x + wide * size, low + y * size,
        ], close: true),
        _green,
        1.3,
      );
    }
  }

  pine(-37, 30, .96);
  pine(-19, 24, .74);
  ink
    ..fill(lines([-24, 34, 8, -22, 38, 34], close: true), orange, 1.8)
    ..fill(
      lines([8, -22, 18, -26, 50, 28, 38, 34], close: true),
      const Color(0xFFC94F0E),
      1.6,
    )
    ..fill(
      lines([-4, 34, 7, -8, 18, 34], close: true),
      const Color(0xFF39424A),
      1.4,
    )
    ..fill(
      lines([7, -8, 10, 2, 7, 34, -4, 34], close: true),
      const Color(0xFFF7D9B8),
      1.2,
    )
    ..thin(lines([8, -22, 8, -30]), 1.6)
    ..thin(lines([-24, 34, -34, 38]), 1)
    ..thin(lines([50, 28, 58, 33]), 1)
    ..thin(lines([-54, 38, 58, 38]), 1.1)
    // The fire.
    ..sticker(drawBlaze, 34, 41, .34)
    ..fill(
      moved(box(0, 0, 25, 5, 2.4), const Offset(34, 53), angle: .2),
      wood,
      1.2,
    )
    ..fill(
      moved(box(0, 0, 25, 5, 2.4), const Offset(34, 53), angle: -.2),
      wood,
      1.2,
    );
  // The axe stands in its block.
  Path axe(Path path) => moved(path, const Offset(-29, 40), angle: .42);
  ink
    ..fill(box(-32, 53, 30, 13, 2), wood)
    ..thin(oval(-32, 48, 24, 5), 1)
    ..fill(axe(box(0, -14, 4.6, 40, 2)), wood)
    ..fill(
      axe(
        Path()
          ..moveTo(-4, 1)
          ..lineTo(5, 1)
          ..quadraticBezierTo(15, 0, 17, 10)
          ..quadraticBezierTo(6, 13, -4, 10)
          ..close(),
      ),
      _iron,
    );
}

void drawPeak(PlanInk ink) {
  final far = lines([-14, 32, 24, -22, 34, -10, 40, -14, 60, 32], close: true);
  final near = lines([-54, 32, -14, -38, -4, -26, 2, -30, 38, 32], close: true);
  ink
    ..fill(oval(-36, -30, 19, 19), amber)
    ..fill(far, _iron)
    ..fill(near, _light, 1.8)
    ..fill(
      lines([
        -14, -38, -4, -26, 2, -30, 11, -14, 4, -8, -1, -15, -8, -6, -14, -14, //
        -22, -5, -28, -14,
      ], close: true),
      const Color(0xFFFBFAF5),
      1.4,
    )
    ..thin(lines([-10, -2, -16, 12, -10, 20, -14, 30]), 1)
    ..thin(lines([12, 0, 8, 12, 16, 22, 14, 30]), 1)
    ..thin(lines([-14, -38, -14, -56]), 1.6)
    ..fill(lines([-14, -56, 2, -51, -14, -46], close: true), orange)
    ..thin(lines([-60, 32, 62, 32]), 1.1);
  // The way up.
  ink
    ..axis(-34, 32, -20, 4)
    ..axis(-20, 4, -15, -34)
    ..sticker(drawCompass, 32, 46, .56)
    ..measure(-61, 30, -61, -36, '2285 m');
}

void drawGamepadPlan(PlanInk ink) {
  ink
    ..sticker(drawGamepad, 0, -6, 1.3)
    ..axis(0, -46, 0, 32)
    ..thin(lines([-28.6, -13, -44, -46, -54, -46]), .9)
    ..thin(lines([37, -13, 44, -46, 54, -46]), .9)
    ..thin(oval(-28.6, -13, 3, 3), 1.2)
    ..thin(oval(37, -13, 3, 3), 1.2)
    ..measure(-49, 42, 49, 42, '160');
}

void drawArcade(PlanInk ink) {
  final side = Path()
    ..moveTo(-26, 58)
    ..lineTo(-26, 8)
    ..lineTo(-32, -4)
    ..lineTo(-26, -10)
    ..lineTo(-26, -52)
    ..lineTo(26, -52)
    ..lineTo(26, -10)
    ..lineTo(32, -4)
    ..lineTo(26, 8)
    ..lineTo(26, 58)
    ..close();
  ink
    ..fill(side, orange, 1.8)
    ..fill(box(0, -46, 46, 11, 2), amber)
    ..fill(box(0, -22, 42, 31, 3), _dark, 1.6)
    ..fill(box(0, -22, 34, 24, 2), const Color(0xFF2B3238), 1);
  // Somebody has to win.
  final guest = Path();
  const rows = [
    '  x  x  ',
    ' xxxxxx ',
    'xx xx xx',
    'xxxxxxxx',
    ' x x xx ',
    'x      x',
  ];
  for (final (y, row) in rows.indexed) {
    for (var x = 0; x < row.length; x++) {
      if (row[x] == 'x') {
        guest.addRect(Rect.fromLTWH(-8 + x * 2.0, -31 + y * 2.0, 2.1, 2.1));
      }
    }
  }
  ink.canvas
    ..drawPath(guest, fill(const Color(0xFF9CC27A)))
    ..drawPath(
      union([box(0, -13, 9, 3, 1), box(0, -15, 3, 4, 0)]),
      fill(const Color(0xFFF7F1E4)),
    );
  ink
    ..fill(lines([-31, -3, 31, -3, 27, 8, -27, 8], close: true), _light, 1.6)
    ..thin(lines([-15, 2, -17, -9]), 1.8)
    ..fill(oval(-17, -11, 8, 8), const Color(0xFFD33F2B))
    ..fill(oval(2, 1.4, 6, 4.4), amber, 1.1)
    ..fill(oval(11, 1.4, 6, 4.4), const Color(0xFF5D9CC4), 1.1)
    ..fill(oval(20, 1.4, 6, 4.4), const Color(0xFFD33F2B), 1.1)
    ..fill(box(0, 30, 25, 31, 2), _dark)
    ..fill(box(0, 24, 13, 9, 1), _iron, 1.1)
    ..thin(lines([-4, 22, -4, 26]), 1.4)
    ..thin(lines([4, 22, 4, 26]), 1.4)
    ..measure(-41, -52, -41, 58, '1.7 m');
}

/// How the next goal is going to be scored.
void drawTactics(PlanInk ink) {
  final field = box(0, 0, 98, 110, 4);
  ink
    ..fill(field, _green, 1.8)
    ..thin(box(0, 0, 86, 98, 0), 1.2)
    ..thin(lines([-43, 0, 43, 0]), 1.2)
    ..thin(oval(0, 0, 30, 30), 1.2)
    ..thin(box(0, -41, 44, 16, 0), 1.2)
    ..thin(box(0, 41, 44, 16, 0), 1.2)
    ..thin(box(0, -46, 20, 6, 0), 1)
    ..thin(box(0, 46, 20, 6, 0), 1);
  final cross = Path()
    ..addPath(lines([-3.4, -3.4, 3.4, 3.4]), Offset.zero)
    ..addPath(lines([3.4, -3.4, -3.4, 3.4]), Offset.zero);
  for (final (x, y) in [
    (-20.0, -26.0),
    (14.0, -22.0),
    (32.0, -4.0),
    (-34.0, -10.0),
  ]) {
    ink.thin(cross.shift(Offset(x, y)), 2.2);
  }
  for (final (x, y) in [
    (-26.0, 26.0),
    (8.0, 14.0),
    (28.0, 28.0),
    (-6.0, 40.0),
  ]) {
    ink.fill(oval(x, y, 10, 10), orange, 1.4);
  }
  void arrow(Path path, Offset tip, double angle) {
    var shown = true;
    final dashes = Path();
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 4) {
        if (shown) dashes.addPath(metric.extractPath(d, d + 4), Offset.zero);
        shown = !shown;
      }
    }
    ink
      ..thin(dashes, 1.6)
      ..tint(
        moved(lines([-3.6, 2, 0, -5, 3.6, 2], close: true), tip, angle: angle),
        ink.ink,
      );
  }

  arrow(curve(-24, 20, -30, 2, -7, -8), const Offset(-5, -9), 1.1);
  arrow(curve(10, 8, 20, -8, 4, -34), const Offset(2, -37), -.45);
}

void drawBallAndWhistle(PlanInk ink) {
  Path turned(Path path) => moved(path, const Offset(14, -30), angle: -.2);
  ink
    ..thin(
      Path()
        ..moveTo(-8, -40)
        ..cubicTo(-40, -62, -54, -28, -34, -20)
        ..cubicTo(-22, -16, -26, -4, -42, -2),
      2,
    )
    ..fill(
      turned(
        union([
          oval(6, 4, 31, 31),
          lines([-26, -11, 8, -11, 8, 0, -26, 0], close: true),
        ]),
      ),
      orange,
      1.8,
    )
    ..fill(turned(oval(6, 4, 14, 14)), _light, 1.4)
    ..fill(turned(box(-10, -10.6, 8, 5, 0)), _dark, 1.1)
    ..thin(turned(oval(-23, -15, 6, 6)), 1.6)
    ..sticker(drawFootball, -2, 26, 1.02, .2)
    ..axis(-44, 26, 40, 26);
  final sound = Path()
    ..addPath(lines([45, -44, 53, -49]), Offset.zero)
    ..addPath(lines([47, -33, 57, -33]), Offset.zero)
    ..addPath(lines([44, -22, 52, -17]), Offset.zero);
  ink.thin(sound, 1.8);
}
