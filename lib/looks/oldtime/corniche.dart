import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/looks/art/lit_ink.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/oldtime/shapes.dart';
import 'package:dayleaf/looks/oldtime/stickers.dart';

// What stands and moves along the Nile in the introduction, on y 0. The shapes
// that do not change are made once, because all of it is drawn in every frame.

final _post = Path()
  ..addPath(lines([-9, 0, 9, 0, 5, -14, -5, -14], close: true), Offset.zero)
  ..addPath(box(0, -72, 4.6, 118, 1), Offset.zero)
  ..addPath(box(0, -44, 9, 4, 1.4), Offset.zero)
  ..addPath(box(0, -100, 9, 4, 1.4), Offset.zero)
  ..addPath(box(0, -130, 15, 4, 1), Offset.zero)
  ..addPath(
    lines([-15, -153, 15, -153, 6, -164, -6, -164], close: true),
    Offset.zero,
  );
final _glass = lines([-6.6, -132, 6.6, -132, 12, -153, -12, -153], close: true);
final _arms = Path()
  ..addPath(lines([-13, -112, 13, -112]), Offset.zero)
  ..addPath(lines([-2, -132, -3.6, -153]), Offset.zero)
  ..addPath(lines([2, -132, 3.6, -153]), Offset.zero);

void paintLampPost(LitInk ink) {
  final light = ink.light;
  light.glow(ink.canvas, const Offset(0, -143), 74, .55);
  ink.canvas.drawPath(
    _glass,
    fill(
      Color.lerp(
        light.on(const Color(0xFFF6E3AE)),
        const Color(0xFFFFE08A),
        light.lamps,
      )!,
    ),
  );
  ink
    ..fill(_post, const Color(0xFF1F4F4A))
    ..line(_arms, const Color(0xFF1F4F4A), 2.4)
    ..fill(both(oval(14, -112, 5, 5)), mustard)
    ..fill(oval(0, -166, 5.4, 6), mustard);
}

final _jar = Path()
  ..moveTo(-6.6, -44)
  ..lineTo(6.6, -44)
  ..quadraticBezierTo(4, -36, 5, -29)
  ..cubicTo(19, -23, 21, -8, 9, 0)
  ..lineTo(-9, 0)
  ..cubicTo(-21, -8, -19, -23, -5, -29)
  ..quadraticBezierTo(-4, -36, -6.6, -44)
  ..close();
final _jarShade = Path()
  ..moveTo(1.6, -29)
  ..cubicTo(12, -22, 13, -8, 4, 0)
  ..lineTo(9, 0)
  ..cubicTo(21, -8, 19, -23, 5, -29)
  ..close();
final _jarPrint = lines([
  -13, -13, -8.6, -9.6, -4.3, -13, 0, -9.6, 4.3, -13, 8.6, -9.6, 13, -13, //
]);

/// Clay jars with a lid, for cool water.
void paintJars(LitInk ink) {
  for (final (x, size) in const [(-12.0, 1.0), (13.0, .82)]) {
    ink
      ..fill(moved(_jar, Offset(x, 0), scale: size), clay)
      ..fill(moved(_jarShade, Offset(x, 0), scale: size), clayShade)
      ..line(moved(_jarPrint, Offset(x, 0), scale: size), cream, 1.3)
      ..fill(moved(box(0, -45, 16, 4, 1.6), Offset(x, 0), scale: size), brass)
      ..fill(moved(oval(0, -48.6, 5, 5), Offset(x, 0), scale: size), brass);
  }
}

final _cat = union([
  Path()
    ..moveTo(-9, 0)
    ..cubicTo(-13, -13, -7, -24, -1, -24)
    ..cubicTo(6, -24, 12, -13, 9, 0)
    ..close(),
  oval(-1, -28, 15, 12.4),
  lines([-8, -30, -7.6, -38.6, -2, -33.6], close: true),
  lines([6, -30, 5.6, -38.6, 0, -33.6], close: true),
]);

/// It watches the boats, and only its tail and ears are awake.
void paintCat(LitInk ink, double seconds) {
  final swing = 5 * sin(seconds * 1.5);
  ink
    ..line(
      Path()
        ..moveTo(7, -2)
        ..cubicTo(
          17,
          2,
          22,
          -6 - swing * .4,
          17 + swing * .5,
          -13 - swing * .3,
        ),
      coffee,
      3.8,
    )
    ..fill(_cat, coffee);
}

final _leaves = () {
  final all = Path();
  for (final (x, y, angle) in const [
    (0.0, -31.0, 0.0),
    (-8.0, -28.0, -.7),
    (8.0, -28.0, .7),
    (-5.0, -23.0, -1.1),
    (5.0, -23.0, 1.1),
    (0.0, -22.0, 0.0),
  ]) {
    all.addPath(
      moved(oval(0, 0, 8, 13), Offset(x, y), angle: angle),
      Offset.zero,
    );
  }
  return all;
}();

/// Basil in a pot, against the mosquitoes.
void paintBasil(LitInk ink, double seconds, double gust) {
  ink.canvas
    ..save()
    ..skew(.05 * sin(seconds * 1.6) - .22 * gust, 0);
  ink
    ..line(lines([0, -12, 0, -28]), const Color(0xFF4C6B34), 2)
    ..fill(_leaves, const Color(0xFF6B8F47));
  ink.canvas.restore();
  ink
    ..fill(lines([-10, -14, 10, -14, 7, 0, -7, 0], close: true), clay)
    ..fill(box(0, -14, 23, 5, 1.4), clayShade);
}

final _note = union([
  moved(oval(0, 0, 5.4, 4), Offset.zero, angle: -.3),
  box(2.2, -5.6, 1.4, 11, .4),
  lines([1.6, -11, 6.4, -8.6, 6, -5.6, 2.6, -7.6], close: true),
]);

/// A small table with the radio on it, which plays all day.
void paintRadioTable(LitInk ink, double seconds) {
  ink
    ..line(lines([-13, -24, -18, 0]), walnutShade, 3)
    ..line(lines([13, -24, 18, 0]), walnutShade, 3)
    ..line(lines([-15.6, -10, 15.6, -10]), walnutShade, 2)
    ..fill(box(0, -25, 46, 4.6, 1.6), walnut);
  ink.canvas
    ..save()
    ..translate(0, -46)
    ..scale(.56);
  drawRadio(ink);
  ink.canvas.restore();
  for (var i = 0; i < 2; i++) {
    final t = (seconds * .34 + i / 2) % 1;
    ink.canvas.drawPath(
      moved(
        _note,
        Offset(-12 - 13 * t + 5 * sin(t * 9 + i), -70 - 36 * t),
        scale: 1.1,
        angle: .2 * sin(t * 7),
      ),
      fill(ink.light.on(cream).withValues(alpha: sin(pi * t))),
    );
  }
}

/// The windows of a tram, for when they are lit.
final _tramWindows = Path()
  ..addPath(box(-26, -6.6, 11, 13, 2.4), Offset.zero)
  ..addPath(box(-12, -6.6, 11, 13, 2.4), Offset.zero)
  ..addPath(box(2, -6.6, 11, 13, 2.4), Offset.zero)
  ..addPath(box(19, -5, 9, 13, 1.8), Offset.zero);

void paintTram(LitInk ink) {
  drawTram(ink);
  final lamps = ink.light.lamps;
  if (lamps == 0) return;
  ink.canvas.drawPath(
    _tramWindows,
    fill(const Color(0xFFFFDC8C).withValues(alpha: .9 * lamps)),
  );
  ink.light.glow(ink.canvas, const Offset(-38, 13), 30, .7);
}

final _sail = Path()
  ..moveTo(5, -47)
  ..cubicTo(20, -32, 26, -16, 26, -5)
  ..quadraticBezierTo(6, -8, -18, -3)
  ..close();
final _hull = Path()
  ..moveTo(-27, -3)
  ..quadraticBezierTo(0, 3, 28, -5)
  ..quadraticBezierTo(23, 7, 12, 7)
  ..lineTo(-14, 7)
  ..quadraticBezierTo(-23, 6, -27, -3)
  ..close();

void paintSailingBoat(LitInk ink, double seconds) {
  ink.canvas
    ..save()
    ..rotate(.035 * sin(seconds * 1.2));
  ink
    ..line(lines([1, 0, 1, -34]), walnutShade, 2.2)
    ..fill(_sail, cream)
    ..line(lines([6, -49, -20, -2]), walnut, 2.2)
    ..fill(_hull, walnut)
    ..line(curve(-23, .6, 0, 5.6, 24, -1), cream, 1.6);
  ink.canvas.restore();
}

final _wings = Path()
  ..moveTo(-1.6, 0)
  ..quadraticBezierTo(-4, -3, -10, -1.4)
  ..quadraticBezierTo(-5, 1.6, 0, 2)
  ..quadraticBezierTo(5, 1.6, 10, -1.4)
  ..quadraticBezierTo(4, -3, 1.6, 0)
  ..close();
final _birdBody = Path()
  ..moveTo(-6, 2)
  ..quadraticBezierTo(0, -2.4, 6, 0)
  ..quadraticBezierTo(3, 3.4, -6, 2)
  ..close();

/// Pigeons in one flock, around the roof they belong to.
void paintPigeons(Canvas canvas, Color color, double seconds) {
  for (var i = 0; i < 9; i++) {
    final own = i * .27 + .1 * sin(i * 5.0);
    final way = seconds * .62 + own;
    final at = Offset(
      78 * cos(way) + 9 * sin(i * 3.1),
      24 * sin(way) + 8 * cos(i * 4.3),
    );
    // They turn towards us and away again.
    final near = 1 + .18 * sin(way);
    final beat = sin(seconds * 9 + i * 1.7);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(sin(way) > 0 ? -.62 * near : .62 * near, .62 * near)
      ..drawPath(_birdBody, fill(color))
      ..scale(1, .5 + 1.1 * beat)
      ..drawPath(_wings, fill(color))
      ..restore();
  }
}
