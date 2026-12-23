import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/looks/art/lit_ink.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/workshop/shapes.dart';

// What stands and moves along the road of the introduction, on y 0. The shapes
// that do not change are made once, because all of it is drawn in every frame.

const _pole = Color(0xFF59656D);
const _rubber = Color(0xFF3A434A);
const _rust = Color(0xFFD9480F);

final _pumpTower = Path()
  ..addPath(lines([-15, 0, -3, -132]), Offset.zero)
  ..addPath(lines([15, 0, 3, -132]), Offset.zero)
  ..addPath(lines([-11.6, -38, 11.6, -38]), Offset.zero)
  ..addPath(lines([-8.4, -72, 8.4, -72]), Offset.zero)
  ..addPath(lines([-5.6, -104, 5.6, -104]), Offset.zero)
  ..addPath(lines([-15, 0, 11.6, -38, -8.4, -72, 5.6, -104]), Offset.zero)
  ..addPath(lines([15, 0, -11.6, -38, 8.4, -72, -5.6, -104]), Offset.zero);

final _vane = lines([
  0, -138, 28, -150, 34, -150, 34, -128, 28, -128, //
], close: true);

final _blades = () {
  final all = Path();
  for (var i = 0; i < 14; i++) {
    all.addPath(
      moved(
        lines([-1.2, -8, 1.8, -8, 5.2, -27, -2.4, -27], close: true),
        Offset.zero,
        angle: i * pi / 7,
      ),
      Offset.zero,
    );
  }
  return all;
}();

final _hoops = Path()
  ..addOval(Rect.fromCircle(center: Offset.zero, radius: 17))
  ..addOval(Rect.fromCircle(center: Offset.zero, radius: 26));

void paintWindPump(LitInk ink, double seconds, double gust) {
  ink
    ..line(_pumpTower, const Color(0xFF3F4A52), 2.2)
    ..fill(_vane, orange)
    ..line(lines([0, -138, 28, -139]), iron, 2.4);
  ink.canvas
    ..save()
    ..translate(0, -138)
    ..rotate(seconds * 1.1 + gust * .8);
  ink
    ..fill(_blades, steelLight)
    ..line(_hoops, const Color(0xFF6B7880), 1.2);
  ink.canvas.restore();
  ink.fill(oval(0, -138, 8, 8), iron);
}

final _posts = Path()
  ..addPath(box(-9, -58, 4, 128, 1), Offset.zero)
  ..addPath(box(13, -58, 4, 128, 1), Offset.zero)
  ..addPath(box(2, -78, 26, 3, 1), Offset.zero);

final _arrow = lines([
  -31, -131, -15, -149, -15, -141, 26, -141, 26, -121, -15, -121, -15, -113, //
], close: true);

const _bulbs = [
  Offset(-25, -131), Offset(-17.6, -139.4), Offset(-9, -137.4), //
  Offset(0, -137.4), Offset(9, -137.4), Offset(18, -137.4),
  Offset(22.6, -131), Offset(18, -124.6), Offset(9, -124.6),
  Offset(0, -124.6), Offset(-9, -124.6), Offset(-17.6, -122.6),
];

const _signAt = Offset(3, -168);
final _wheels = [
  gearShape(21, teeth: 10).shift(_signAt),
  gearShape(18.6, teeth: 10).shift(_signAt),
];
final _spannerSign = moved(spannerShape, _signAt, angle: .78, scale: .4);

/// It shows the way to the calendar, with bulbs that run around it.
void paintRoadSign(LitInk ink, double seconds) {
  final light = ink.light;
  ink.fill(_posts, _pole);
  light.glow(ink.canvas, const Offset(2, -140), 62, .34);
  ink
    ..fill(_arrow.shift(const Offset(0, 2.4)), coal)
    ..fill(_arrow, _rust)
    ..line(_arrow, chalk, 1.6);
  final step = (seconds * 3).floor();
  for (final (i, at) in _bulbs.indexed) {
    final isLit = (i - step) % 3 == 0;
    ink.canvas.drawCircle(
      at,
      isLit ? 2.3 : 1.8,
      fill(
        Color.lerp(
          light.on(const Color(0xFFFFE6A3)),
          isLit ? const Color(0xFFFFF3C4) : const Color(0xFFC77A2A),
          .25 + .75 * light.lamps,
        )!,
      ),
    );
  }
  ink
    ..fill(_wheels.first, coal)
    ..fill(_wheels.last, amber)
    ..fill(oval(_signAt.dx, _signAt.dy, 24, 24), iron)
    ..fill(_spannerSign, chalk);
}

final _tyres = () {
  final outside = Path(), side = Path(), tread = Path();
  for (var i = 0; i < 3; i++) {
    final x = i == 1 ? 2.0 : 0.0, y = -7.0 - i * 14;
    outside.addPath(box(x, y, 50, 14.6, 6.6), Offset.zero);
    side.addPath(box(x, y - .6, 46, 10.4, 4.6), Offset.zero);
    for (var k = -4; k <= 4; k++) {
      tread.addPath(lines([k * 5.0 - 1, -4.6, k * 5.0 + 1, 4.6]), Offset(x, y));
    }
  }
  return (outside: outside, side: side, tread: tread);
}();

void paintTyres(LitInk ink) => ink
  ..fill(_tyres.outside, coal)
  ..fill(_tyres.side, _rubber)
  ..line(_tyres.tread, coal, 2.2)
  ..fill(oval(0, -42.4, 40, 6), _rubber)
  ..fill(oval(0, -42.4, 24, 3.4), coal);

final _cone = lines([-9.6, -3, -2.2, -29, 2.2, -29, 9.6, -3], close: true);
final _coneBands = within(
  _cone,
  Path()
    ..addRect(const Rect.fromLTRB(-10, -13, 10, -8))
    ..addRect(const Rect.fromLTRB(-10, -22, 10, -18)),
);

void paintCone(LitInk ink) => ink
  ..fill(box(0, -2, 27, 5, 1.6), const Color(0xFFB83E08))
  ..fill(_cone, orange)
  ..fill(_coneBands, chalk);

/// For oil.
void paintCan(LitInk ink) => ink
  ..line(curve(6, -20, 20, -22, 12, -8), iron, 2.4)
  ..line(lines([-3, -21, -16, -33]), steelShade, 3)
  ..fill(
    lines([-11, 0, -8, -18, 8, -18, 11, 0], close: true),
    const Color(0xFF35658F),
  )
  ..fill(box(0, -20, 12, 5, 1.6), steel)
  ..fill(box(0, -6.6, 20.6, 3, 0), amber);

final _hose = Path()
  ..moveTo(14, -44)
  ..cubicTo(28, -46, 24, -8, 17, -20)
  ..lineTo(17, -30);

/// A flash, 7 units tall.
final _flash = lines([
  1.2, -3.6, -2.4, .6, -.3, .6, -1.2, 3.6, 2.4, -.8, .3, -.8, //
], close: true);

/// An old one, with a globe that is lit after dark.
void paintPump(LitInk ink, double seconds) {
  final light = ink.light;
  light.glow(ink.canvas, const Offset(0, -72), 40, .5);
  ink
    ..line(_hose, coal, 2.8)
    ..fill(box(0, -3, 37, 7, 2), _pole)
    ..fill(box(0, -32, 29, 56, 5), orange)
    ..fill(box(-11.6, -32, 3.4, 52, 1.6), const Color(0xFFFF9A5C))
    ..fill(box(0, -48, 21, 15, 3), iron)
    ..fill(box(0, -48, 17, 11, 2), chalk)
    ..line(lines([-5, -45, 3, -50]), const Color(0xFFD33F2B), 1.6)
    ..fill(box(0, -20, 21, 9, 2), chalk)
    ..fill(_flash.shift(const Offset(0, -20)), orange)
    ..fill(box(0, -61, 12, 4, 1), steel)
    ..fill(oval(0, -72, 21, 21), steelShade);
  final flicker = .92 + .08 * sin(seconds * 9);
  ink.canvas
    ..drawPath(
      oval(0, -72, 17, 17),
      fill(
        Color.lerp(
          light.on(chalk),
          const Color(0xFFFFEDB0),
          light.lamps * flicker,
        )!,
      ),
    )
    ..drawPath(moved(_flash, const Offset(0, -72), scale: 1.5), fill(orange));
}

final _planeBody = Path()
  ..moveTo(-21, -1)
  ..quadraticBezierTo(-20, -7, -11, -7)
  ..lineTo(-3, -7.4)
  ..lineTo(24, -3)
  ..lineTo(25, 0)
  ..quadraticBezierTo(4, 7, -12, 6)
  ..quadraticBezierTo(-21, 5, -21, -1)
  ..close();
final _planeWings = Path()
  ..addPath(lines([17, -4, 22, -15, 28, -15, 26, -2], close: true), Offset.zero)
  ..addPath(lines([-8, 2, 9, 2, 14, 7, 0, 7], close: true), Offset.zero);
final _cockpit = Path()
  ..moveTo(-9, -7)
  ..quadraticBezierTo(-5, -13, 3, -12)
  ..lineTo(8, -6)
  ..close();
final _trail = Path()
  ..addPath(lines([36, 1, 45, 1]), Offset.zero)
  ..addPath(lines([52, 1, 61, 1]), Offset.zero)
  ..addPath(lines([68, 1, 77, 1]), Offset.zero)
  ..addPath(lines([84, 1, 93, 1]), Offset.zero);

/// Seen from the side, on its way to the left.
void paintSmallPlane(LitInk ink, double seconds) {
  final turn = 12 * sin(seconds * 40);
  ink.canvas.drawPath(_trail, pen(const Color(0x66F7F5EE), 1.6));
  ink
    ..fill(_planeBody, chalk)
    ..fill(_planeWings, _rust)
    ..line(lines([-20, 1, 24, -1]), orange, 2.4)
    ..fill(_cockpit, const Color(0xFF5D9CC4))
    ..fill(oval(-23, 0, 4, 5), iron);
  ink.canvas.drawPath(
    lines([-24, -turn, -24, turn]),
    pen(const Color(0xB3E8EDEE), 1.8),
  );
}

final _seat = Path()
  ..moveTo(-24, -20)
  ..quadraticBezierTo(-14, -17, -3, -17)
  ..lineTo(-3, -13)
  ..lineTo(-20, -13)
  ..close();
final _tank = Path()
  ..moveTo(-4, -13)
  ..quadraticBezierTo(-3, -23, 6, -22)
  ..quadraticBezierTo(13, -21, 12, -14)
  ..close();
final _back = Path()
  ..moveTo(-12, -19)
  ..quadraticBezierTo(-12, -36, 0, -41)
  ..lineTo(6, -37)
  ..quadraticBezierTo(-1, -29, -2, -18)
  ..close();

/// With the wind from the front, on its way to the right.
void paintRider(LitInk ink, double seconds) {
  const back = Offset(-20, -8), front = Offset(21, -8);
  final lamp = ink.light.lamps;
  if (lamp > 0) {
    ink.canvas.drawPath(
      lines([26, -19, 92, -30, 92, 0], close: true),
      Paint()
        ..shader = Gradient.linear(
          const Offset(26, -18),
          const Offset(92, -14),
          [
            const Color(0xFFFFE6A3).withValues(alpha: .6 * lamp),
            const Color(0x00FFE6A3),
          ],
        ),
    );
  }
  // Dust.
  for (var i = 0; i < 4; i++) {
    final t = (seconds * 1.6 + i / 4) % 1;
    ink.canvas.drawCircle(
      Offset(-28 - 30 * t, -3 - 7 * t),
      2 + 5 * t,
      fill(const Color(0xFFD9C6A4).withValues(alpha: .4 * (1 - t))),
    );
  }
  final wheels = Path(), spokes = Path();
  for (final wheel in [back, front]) {
    wheels.addOval(Rect.fromCircle(center: wheel, radius: 7.4));
    for (var i = 0; i < 3; i++) {
      final way = Offset.fromDirection(seconds * 11 + i * pi / 3, 6.4);
      spokes
        ..moveTo(wheel.dx - way.dx, wheel.dy - way.dy)
        ..lineTo(wheel.dx + way.dx, wheel.dy + way.dy);
    }
  }
  ink
    ..line(wheels, coal, 3.6)
    ..line(spokes, steel, 1)
    ..line(lines([12, -22, 21, -8]), steel, 2.6)
    ..line(lines([-20, -8, -4, -9]), steel, 2.6)
    ..fill(box(0, -9, 17, 9, 3), const Color(0xFF66727A))
    ..line(lines([-2, -5, -26, -5.4]), steelLight)
    ..fill(_seat, coal)
    ..fill(_back, const Color(0xFF7A4527))
    ..fill(_tank, orange)
    ..line(lines([-9, -19, 4, -15, 0, -5]), denim, 5)
    ..line(lines([0, -5, 5, -4]), coal, 3.4)
    ..line(lines([10, -24, 15, -27]), coal, 2.2)
    ..line(lines([0, -36, 6, -27, 14, -26]), const Color(0xFF8E5532), 4)
    ..fill(oval(6, -46, 14.6, 14.6), orange)
    ..fill(box(10, -45.6, 8, 5, 2), coal)
    ..line(lines([1, -51, 7, -52]), chalk, 1.6)
    ..fill(oval(23, -20, 5.4, 6), amber);
}
