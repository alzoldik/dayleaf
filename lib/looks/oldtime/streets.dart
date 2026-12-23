import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/oldtime/press_ink.dart';
import 'package:dayleaf/looks/oldtime/shapes.dart';
import 'package:dayleaf/looks/oldtime/stickers.dart';

const _lit = Color(0xFFFFD56B);

Path crescent(double radius) => without(
  oval(0, 0, radius * 2, radius * 2),
  oval(radius * .5, -radius * .16, radius * 1.66, radius * 1.66),
);

/// A palm on y 0, 104 tall.
void drawPalm(StickerInk ink) {
  final trunk = Path()
    ..moveTo(-5.4, 0)
    ..quadraticBezierTo(-5, -40, 3, -78)
    ..lineTo(8, -77)
    ..quadraticBezierTo(4, -40, 6, 0)
    ..close();
  ink.fill(trunk, walnut);
  for (var i = 0; i < 7; i++) {
    final y = -8.0 - i * 10, x = i * i * .11;
    ink.line(
      lines([x - 4, y - 2, x + .6, y + 1, x + 5, y - 2]),
      walnutShade,
      1.4,
    );
  }
  final frond = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(17, -15, 39, 2)
    ..quadraticBezierTo(27, -2, 21, 1)
    ..quadraticBezierTo(15, -4, 10, 1)
    ..quadraticBezierTo(5, -2, 0, 0)
    ..close();
  const top = Offset(5.5, -79);
  for (final (angle, size, isMirrored) in const [
    (.5, .92, false),
    (.5, .92, true),
    (-.18, 1.04, false),
    (-.18, 1.04, true),
    (-.82, .86, false),
    (-.82, .86, true),
  ]) {
    final leaf = moved(frond, Offset.zero, angle: angle, scale: size);
    ink.fill(
      (isMirrored ? mirrored(leaf) : leaf).shift(top),
      angle > 0 ? const Color(0xFF56763C) : const Color(0xFF6F9150),
    );
  }
  ink
    ..fill(oval(2, -74, 7, 9), brick)
    ..fill(oval(9.6, -73, 7, 9), brick);
}

void drawStreetLamp(PressInk ink) {
  ink
    ..tint(oval(0, -44, 66, 66), mustard.withValues(alpha: .3))
    ..fill(crescent(11).shift(const Offset(38, -46)), mustard)
    ..fill(star(5, 4.4, 1.9).shift(const Offset(30, -18)), mustard, 1)
    ..fill(star(5, 3.6, 1.5).shift(const Offset(-34, -30)), mustard, 1)
    ..fill(lines([-13, 60, 13, 60, 9, 49, -9, 49], close: true), coffee)
    ..fill(box(0, 46, 15, 6, 1.6), tealShade)
    ..fill(box(0, 7, 5.6, 74, 1), tealShade)
    ..fill(box(0, 26, 10, 4, 1.4), teal)
    ..fill(box(0, -7, 10, 4, 1.4), teal)
    ..line(lines([-15, -16, 15, -16]), tealShade, 3.6)
    ..fill(both(oval(17, -16, 5.4, 5.4)), mustard)
    ..fill(lines([-8, -29, 8, -29, 14, -55, -14, -55], close: true), _lit, 1.7)
    ..thin(lines([-2.6, -29, -4.4, -55]), 1.2)
    ..thin(lines([2.6, -29, 4.4, -55]), 1.2)
    ..fill(box(0, -27.6, 19, 4.4, 1), tealShade)
    ..fill(lines([-18, -55, 18, -55, 7, -67, -7, -67], close: true), teal, 1.6)
    ..fill(oval(0, -70, 6, 7), mustard);
  // Whoever lives here.
  ink
    ..line(
      Path()
        ..moveTo(33, 58)
        ..cubicTo(46, 62, 50, 50, 43, 44),
      coffee,
      4.6,
    )
    ..fill(
      Path()
        ..moveTo(17, 60)
        ..cubicTo(14, 46, 20, 35, 26, 35)
        ..cubicTo(33, 35, 39, 46, 36, 60)
        ..close(),
      coffee,
    )
    ..fill(
      union([
        oval(26, 30, 16, 13),
        lines([18.6, 28, 19, 19, 25, 24], close: true),
        lines([33.4, 28, 33, 19, 27, 24], close: true),
      ]),
      coffee,
    )
    ..thin(lines([-40, 60.6, 52, 60.6]), 1.2);
}

void drawPyramids(PressInk ink) {
  final rays = Path();
  const sun = Offset(24, -30);
  for (var i = 0; i < 14; i++) {
    final way = Offset.fromDirection(i * pi / 7 + .1);
    final from = sun + way * 23, to = sun + way * (i.isEven ? 32 : 28);
    rays
      ..moveTo(from.dx, from.dy)
      ..lineTo(to.dx, to.dy);
  }
  ink
    ..thin(rays, 1.8)
    ..fill(oval(sun.dx, sun.dy, 37, 37), brick, 1.6)
    ..fill(lines([18, 40, 42, 4, 62, 40], close: true), pine)
    ..fill(lines([42, 4, 62, 40, 48, 40], close: true), brass)
    ..fill(lines([-46, 40, -2, -18, 38, 40], close: true), mustard, 1.7)
    ..fill(lines([-2, -18, 38, 40, 10, 40], close: true), brass, 1.4);
  final stones = Path();
  for (final (y, from, to) in const [
    (-6.0, -8.0, 1.0),
    (6.0, -16.0, -5.0),
    (6.0, -1.0, 4.0),
    (18.0, -26.0, -12.0),
    (18.0, -6.0, 5.0),
    (30.0, -35.0, -22.0),
    (30.0, -15.0, 6.0),
  ]) {
    stones.addPath(lines([from, y, to, y]), Offset.zero);
  }
  ink
    ..thin(stones, 1)
    ..sticker(drawPalm, -40, 53, .74)
    ..thin(curve(-60, 53, -10, 47, 62, 52), 1.3)
    ..thin(curve(-20, 58, 14, 55, 40, 58), 1);
}

void drawTaxi(PressInk ink) {
  final body = lines([
    -58, 13, -58, -1, -54, -8, -31, -10.4, -20, -29, 17, -29, 29, -10.4, //
    52, -7.4, 58, 0, 58, 13,
  ], close: true);
  ink
    // Somebody is coming back from the seaside.
    ..fill(box(-9, -42, 25, 15, 2.4), walnut)
    ..fill(box(11, -39.6, 15, 10, 2), brick)
    ..thin(lines([-15, -49, -15, -35]), 1.4)
    ..thin(lines([-3, -49, -3, -35]), 1.4)
    ..thin(lines([-24, -33.4, 21, -33.4]), 2)
    ..thin(lines([-18, -33, -18, -29]), 1.6)
    ..thin(lines([15, -33, 15, -29]), 1.6)
    ..fill(body, coffee, 1.8)
    ..fill(
      within(body, Path()..addRect(const Rect.fromLTRB(-28, -11, 26, 14))),
      cream,
      1.4,
    )
    ..fill(
      lines([-26, -11, -17.6, -25.6, -3.4, -25.6, -3.4, -11], close: true),
      tealLight,
    )
    ..fill(
      lines([.6, -11, .6, -25.6, 14.6, -25.6, 24, -11], close: true),
      tealLight,
    )
    ..thin(lines([-1.4, -28, -1.4, 13]), 1.3)
    ..thin(lines([-10, -5, -5, -5]), 1.8)
    ..thin(lines([5, -5, 10, -5]), 1.8)
    ..fill(oval(53.6, -1, 7, 8), _lit)
    ..fill(box(-56, -.6, 5, 7, 1.4), brick, 1.2)
    ..fill(box(56, 12, 13, 5, 2.4), const Color(0xFFD5D3C4))
    ..fill(box(-56, 12, 13, 5, 2.4), const Color(0xFFD5D3C4));
  for (final x in [-34.0, 35.0]) {
    ink
      ..fill(oval(x, 14, 26, 26), coffee, 1.8)
      ..fill(oval(x, 14, 13, 13), const Color(0xFFD5D3C4))
      ..thin(oval(x, 14, 5, 5), 1.2);
  }
  ink
    ..thin(lines([-66, 27.4, 66, 27.4]), 1.2)
    ..thin(lines([-44, 33, -22, 33]), 1)
    ..thin(lines([4, 33, 40, 33]), 1);
}

void drawTramStop(PressInk ink) {
  ink
    ..thin(lines([-58, -47, 62, -47]), 1.3)
    ..thin(lines([-52, -47, -52, 40]), 2.6)
    ..fill(box(-52, -20, 15, 19, 3), brick)
    ..thin(lines([-56, -24, -48, -24]), 1.2)
    ..thin(lines([-56, -19, -48, -19]), 1.2)
    ..sticker(drawTram, 8, 0, 1.24)
    ..thin(lines([-58, 40, 62, 40]), 1.2);
}

void drawNile(PressInk ink) {
  final birds = Path()
    ..addPath(curve(0, 0, 3, -5, 7, -1), const Offset(30, -42))
    ..addPath(curve(7, -1, 11, -5, 14, 0), const Offset(30, -42))
    ..addPath(curve(0, 0, 2, -4, 5, -1), const Offset(44, -28))
    ..addPath(curve(5, -1, 8, -4, 10, 0), const Offset(44, -28));
  ink
    ..sticker(drawFelucca, 0, 0, 1.32)
    ..thin(birds, 1.4)
    ..thin(curve(-40, 53, -30, 49, -18, 53), 1.3)
    ..thin(curve(6, 55, 18, 51, 32, 55), 1.3);
}

/// A lantern under the flags of a feast.
void drawFeast(PressInk ink) {
  Offset on(double t) => Offset(-60 + 120 * t, -58 + 4 * 15 * t * (1 - t));
  final string = Path()..moveTo(-60, -58);
  for (var t = .05; t < 1.02; t += .05) {
    final at = on(t);
    string.lineTo(at.dx, at.dy);
  }
  const colors = [brick, mustard, teal];
  for (var i = 0; i < 8; i++) {
    if (i == 3 || i == 4) continue;
    final a = on(i / 8 + .012), b = on((i + 1) / 8 - .012);
    ink.fill(
      lines([
        a.dx, a.dy, b.dx, b.dy, (a.dx + b.dx) / 2, (a.dy + b.dy) / 2 + 15, //
      ], close: true),
      colors[i % 3],
      1.2,
    );
  }
  ink
    ..thin(string, 1.5)
    ..tint(oval(0, 18, 84, 84), mustard.withValues(alpha: .28))
    ..sticker(drawLantern, 0, 11, 1.36);
}
