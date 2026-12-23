import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/dracula/castle.dart';
import 'package:dayleaf/looks/dracula/shapes.dart';
import 'package:dayleaf/looks/dracula/stickers.dart';

const _stone = Color(0xFF9A90B6);
const _stoneShade = Color(0xFF6B6189);
const _stoneLight = Color(0xFFC7BEDD);
const _earth = Color(0xFF231C35);
const _grass = Color(0xFF55785A);
const _dark = Color(0xFF1C1629);

/// Each is x, y, size and angle.
void drawBats(
  StickerInk ink,
  List<(double, double, double, double)> bats, [
  Color color = const Color(0xFF8B79BC),
]) {
  for (final (x, y, size, angle) in bats) {
    ink.fill(moved(batShape, Offset(x, y), scale: size, angle: angle), color);
  }
}

void _within(StickerInk ink, Offset at, double size, void Function() draw) {
  ink.canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(size);
  draw();
  ink.canvas.restore();
}

/// Moonlight behind what is dark itself.
void _glow(StickerInk ink, Offset at, double radius, [int color = 0xCFC2EE]) =>
    ink.canvas.drawCircle(
      at,
      radius,
      Paint()
        ..shader = Gradient.radial(at, radius, [
          Color(0x59000000 | color),
          Color(color),
        ]),
    );

void drawGraves(StickerInk ink) {
  final mound = Path()
    ..moveTo(-52, 48)
    ..cubicTo(-40, 26, -14, 28, 0, 32)
    ..cubicTo(18, 24, 44, 30, 53, 48)
    ..close();
  Path slab(double inset) => Path()
    ..moveTo(-20 + inset, 40)
    ..lineTo(-20 + inset, -20)
    ..cubicTo(
      -20 + inset,
      -50 + inset,
      20 - inset,
      -50 + inset,
      20 - inset,
      -20,
    )
    ..lineTo(20 - inset, 40)
    ..close();
  final cross = moved(
    union([box(0, 0, 8, 62, 1.4), box(0, -12, 30, 8, 1.4)]),
    const Offset(33, 12),
    angle: .12,
  );
  ink
    ..fill(cross, _stoneShade)
    ..fill(cross.shift(const Offset(-2, -.6)), _stone)
    ..fill(moved(slab(0), const Offset(-16, 0), angle: -.05), _stoneShade)
    ..fill(moved(slab(0), const Offset(-19.6, -.8), angle: -.05), _stone)
    ..line(
      moved(slab(5), const Offset(-19.6, -.8), angle: -.05),
      _stoneShade,
      1.4,
    )
    ..fill(
      moved(batShape, const Offset(-20, -18), scale: .66, angle: -.05),
      const Color(0xFF4A3F69),
    )
    ..line(lines([-31, -2, -10, -3]), _stoneShade, 2)
    ..line(lines([-28, 5, -12, 4.4]), _stoneShade, 2)
    ..line(
      lines([-3, -38, -7, -31, -3, -26, -6, -20]),
      const Color(0xFF4A3F69),
      1.3,
    )
    ..line(curve(-37, -14, -36, -32, -26, -38), _stoneLight, 2)
    ..fill(mound, _earth)
    ..fill(within(mound, oval(-18, 34, 62, 14)), const Color(0xFF342A4E));
  final blades = Path();
  for (var x = -46.0; x < 50; x += 5.4) {
    final low = 48 - 15 * cos(x / 36).abs();
    blades
      ..moveTo(x - 1.6, low + 4)
      ..lineTo(x + (x % 3 - 1), low - 5 - (x * 7 % 5).abs())
      ..lineTo(x + 2, low + 4)
      ..close();
  }
  ink.fill(blades, _grass);
  // Somebody wants to get out.
  _within(ink, const Offset(11, 25), 1, () {
    const skin = Color(0xFF8DB48A), shade = Color(0xFF5F8A63);
    ink
      ..line(lines([0, 14, -1, 0]), skin, 6.4)
      ..line(lines([2.2, 14, 1.4, 1]), shade, 2)
      ..line(lines([-3, -1, -6.4, -10]), skin, 2.8)
      ..line(lines([-1.2, -2, -2, -13.4]), skin, 2.8)
      ..line(lines([1, -2, 2.4, -12.6]), skin, 2.8)
      ..line(lines([2.6, 0, 6.4, -8.4]), skin, 2.8)
      ..line(lines([-2, 3, -8, 1]), skin, 2.8);
  });
  paintMist(ink.canvas, const Offset(-6, 46), 96);
}

/// It hangs from the moon by its feet.
void drawSleepingBat(StickerInk ink) {
  _glow(ink, const Offset(-4, -12), 62, 0xF6E3B4);
  final moon = without(oval(-4, -14, 74, 74), oval(12, -24, 64, 64));
  ink
    ..fill(moon, moonlight)
    ..fill(within(moon, oval(-30, -2, 9, 9)), const Color(0xFFDCC48C))
    ..fill(within(moon, oval(-16, 14, 6, 6)), const Color(0xFFDCC48C))
    ..fill(within(moon, oval(-34, -20, 5, 5)), const Color(0xFFDCC48C));
  // Folded in its wings, upside down.
  final body = Path()
    ..moveTo(0, -4)
    ..cubicTo(13, 2, 13, 22, 6, 33)
    ..quadraticBezierTo(0, 37, -6, 33)
    ..cubicTo(-13, 22, -13, 2, 0, -4)
    ..close();
  _within(ink, const Offset(19, 15), 1, () {
    ink
      ..line(both(lines([-2.4, -9, -2.6, -2])), night, 2)
      ..fill(both(lines([-7, 38, -9.4, 50, -1.4, 41], close: true)), night)
      ..fill(oval(0, 37, 15, 13), night)
      ..fill(body, violet)
      ..line(curve(0, -3, 5, 14, 0, 33), vein, 1.6)
      ..line(curve(-1, -2, -8, 12, -5, 30), vein, 1.2)
      ..line(curve(1, -2, 9, 12, 5.6, 30), vein, 1.2)
      ..line(both(curve(-5, 38, -3.4, 36, -1.8, 38)), bone, 1.2);
  });
  ink
    ..fill(star(4, 7, 2).shift(const Offset(34, -42)), moonlight)
    ..fill(star(4, 4.6, 1.4).shift(const Offset(43, -18)), moonlight)
    ..fill(star(4, 5, 1.5).shift(const Offset(-38, 40)), moonlight)
    ..fill(oval(16, -34, 2, 2), moonlight);
}

void drawRavenTree(StickerInk ink) {
  paintMoon(ink.canvas, const Offset(10, -34), radius: 30);
  final trunk = Path()
    ..moveTo(-18, 72)
    ..cubicTo(-10, 50, -14, 30, -10, 8)
    ..cubicTo(-9, -4, -14, -14, -22, -26)
    ..lineTo(-18.6, -29)
    ..cubicTo(-10, -18, -6, -12, -4, -6)
    ..cubicTo(0, -20, -2, -34, -8, -48)
    ..lineTo(-4, -50)
    ..cubicTo(3, -36, 5, -22, 3, -4)
    ..cubicTo(12, -8, 22, -10, 40, -9)
    ..lineTo(40, -5.6)
    ..cubicTo(22, -4, 10, 0, 4, 10)
    ..cubicTo(2, 30, 6, 52, 18, 72)
    ..close();
  ink
    ..fill(trunk, _dark)
    ..line(curve(-19, -26, -30, -31, -42, -28), _dark, 3)
    ..line(curve(-32, -30, -40, -38, -42, -46), _dark, 2)
    ..line(curve(-6, -48, -16, -58, -26, -60), _dark, 2.4)
    ..line(curve(-6, -48, 0, -60, 10, -66), _dark, 2.4)
    ..line(curve(0, -58, -4, -64, -4, -70), _dark, 1.8)
    ..line(curve(28, -8, 42, -16, 48, -26), _dark, 2)
    ..line(curve(-7, 14, -26, 8, -36, 14), _dark, 3)
    ..line(curve(-28, 10, -36, 2, -44, 4), _dark, 2)
    ..line(curve(-6, 60, -5, 36, -4, 16), const Color(0xFF4A3F69), 1.8)
    ..line(curve(5, 60, 0, 40, -1, 26), const Color(0xFF4A3F69), 1.4)
    // An owl hole, and somebody in it.
    ..fill(oval(-3, 32, 9, 13), const Color(0xFF4A3F69))
    ..fill(oval(-5, 31, 2.6, 3), flame)
    ..fill(oval(-1, 31, 2.6, 3), flame);
  _within(ink, const Offset(24, -27), .62, () => drawBird(ink));
  // The last leaves.
  final leaf = lines([0, -4, 3, 0, 0, 5, -3, 0], close: true);
  for (final (x, y, angle) in [
    (-34.0, 34.0, .6),
    (28.0, 28.0, -.7),
    (38.0, 52.0, .3),
  ]) {
    ink.fill(moved(leaf, Offset(x, y), angle: angle, scale: 1.1), blood);
  }
  paintMist(ink.canvas, const Offset(0, 72), 96);
}

void drawCloudyMoon(StickerInk ink) {
  paintMoon(ink.canvas, Offset.zero, radius: 38);
  Path cloud(double x, double y, double size) => moved(
    union([box(0, 4, 62, 9, 4.5), oval(-12, 0, 26, 18), oval(9, -2, 30, 22)]),
    Offset(x, y),
    scale: size,
  );
  ink
    ..fill(cloud(22, 18, 1), const Color(0xF23B3160))
    ..fill(cloud(20, 20.6, .94), const Color(0xF2524682))
    ..fill(cloud(-26, 34, .8), const Color(0xF23B3160))
    ..fill(cloud(-27, 36, .74), const Color(0xF2655895))
    ..fill(cloud(-28, -24, .56), const Color(0xE63B3160));
  drawBats(ink, const [(2, -4, .8, -.14)], _dark);
  drawBats(ink, const [(30, 48, .46, .16), (-36, 6, .4, -.2)]);
}

void drawCat(StickerInk ink) {
  _glow(ink, const Offset(0, -22), 56);
  final tail = Path()
    ..moveTo(18, 4)
    ..cubicTo(44, 6, 40, -22, 32, -30)
    ..cubicTo(26, -38, 38, -46, 43, -38);
  final body = Path()
    ..moveTo(-15, 8)
    ..cubicTo(-20, -14, -14, -26, -4, -30)
    ..cubicTo(14, -34, 24, -14, 22, 8)
    ..close();
  ink
    ..line(tail, _dark, 6)
    ..fill(body, _dark)
    ..fill(
      union([
        oval(-7, -38, 30, 26),
        lines([-20, -44, -21, -60, -8, -50], close: true),
        lines([5, -46, 9, -60, -5, -51], close: true),
      ]),
      _dark,
    )
    ..fill(lines([-18, -47, -18.4, -55, -12.4, -49.6], close: true), violet)
    ..fill(lines([3, -48, 6, -55, -1.4, -50.6], close: true), violet)
    ..fill(oval(-13, -39, 8, 8.4), flame)
    ..fill(oval(-1, -39, 8, 8.4), flame)
    ..fill(oval(-13, -39, 2.2, 7), _dark)
    ..fill(oval(-1, -39, 2.2, 7), _dark)
    ..fill(
      lines([-8.6, -34, -5.4, -34, -7, -32], close: true),
      const Color(0xFFE07A8B),
    )
    ..line(
      both(lines([10, -34, 20, -36.4, 10, -32, 20, -31]))
          .shift(const Offset(-7, 0)),
      const Color(0xFF8E79C4),
      1,
    )
    ..line(curve(19, -10, 21, -2, 20, 6), const Color(0xFF4A3F69), 2)
    ..line(lines([-9, 2, -9, 8]), const Color(0xFF4A3F69), 1.4)
    ..line(lines([2, 2, 2, 8]), const Color(0xFF4A3F69), 1.4);
  _within(ink, const Offset(0, 36), 1.02, () => drawPumpkin(ink));
}

void drawWitchHat(StickerInk ink) {
  const felt = Color(0xFF4A3B78),
      light = Color(0xFF6A58A4),
      deep = Color(0xFF332858);
  final cone = Path()
    ..moveTo(-26, 26)
    ..cubicTo(-18, 2, -14, -16, -6, -30)
    ..cubicTo(2, -46, 20, -54, 36, -42)
    ..cubicTo(22, -42, 14, -32, 16, -18)
    ..cubicTo(18, 0, 22, 12, 28, 26)
    ..quadraticBezierTo(0, 34, -26, 26)
    ..close();
  ink
    ..fill(oval(0, 30, 100, 27), deep)
    ..fill(oval(0, 27.6, 100, 25), felt)
    ..fill(oval(0, 26, 62, 13), deep)
    ..fill(cone, felt)
    ..fill(
      within(
        cone,
        Path()
          ..moveTo(6, 40)
          ..cubicTo(8, 10, 2, -10, 14, -40)
          ..lineTo(44, -40)
          ..lineTo(44, 40)
          ..close(),
      ),
      deep,
    )
    ..line(curve(-14, 6, -10, -16, 0, -30), light, 3)
    ..line(curve(-8, -14, -1, -10, 6, -14), deep, 1.6)
    ..fill(
      within(
        cone,
        Path()
          ..moveTo(-34, 11)
          ..quadraticBezierTo(0, 21, 34, 9)
          ..lineTo(36, 21)
          ..quadraticBezierTo(0, 34, -34, 22)
          ..close(),
      ),
      blood,
    )
    ..fill(
      without(box(-2, 21.6, 17, 15, 2.4), box(-2, 21.6, 9.6, 7.6, 1.2)),
      gold,
    )
    ..line(lines([-2, 21.6, 5, 21.6]), gold, 2)
    ..line(lines([36, -42, 38, -32]), const Color(0xFFCFC2EE), 1.2)
    ..fill(star(5, 6, 2.6).shift(const Offset(38.6, -27)), gold)
    ..fill(star(4, 6.4, 1.9).shift(const Offset(-36, -20)), moonlight)
    ..fill(star(4, 4.4, 1.4).shift(const Offset(-24, -42)), moonlight)
    ..fill(star(4, 4.8, 1.4).shift(const Offset(38, 4)), moonlight)
    ..fill(oval(-42, 2, 2.4, 2.4), moonlight)
    ..fill(oval(-8, -56, 2.4, 2.4), moonlight);
}

/// Between two branches, with a spider on its way down.
void drawHangingSpider(StickerInk ink) {
  const silk = Color(0xFFCFC2EE), branch = Color(0xFF6E5464);
  const middle = Offset(-4, -26);
  final web = Path();
  const ends = [
    (-46.0, -52.0), (-10.0, -66.0), (34.0, -58.0), (46.0, -24.0), //
    (30.0, 14.0), (-6.0, 22.0), (-38.0, 6.0), (-50.0, -22.0),
  ];
  for (final (x, y) in ends) {
    web
      ..moveTo(middle.dx, middle.dy)
      ..lineTo(x, y);
  }
  for (final t in [.2, .38, .56, .74, .9]) {
    for (var i = 0; i < ends.length; i++) {
      final (x1, y1) = ends[i];
      final (x2, y2) = ends[(i + 1) % ends.length];
      final a = Offset.lerp(middle, Offset(x1, y1), t)!;
      final b = Offset.lerp(middle, Offset(x2, y2), t)!;
      final low = Offset.lerp(middle, (a + b) / 2, .84)!;
      web
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(low.dx, low.dy, b.dx, b.dy);
    }
  }
  ink
    ..line(curve(-52, -60, -20, -76, 40, -62), branch, 4)
    ..line(curve(-50, -62, -58, -20, -44, 16), branch, 4)
    ..line(lines([30, -64, 46, -74]), branch, 2.6)
    ..line(lines([-53, -20, -60, -6]), branch, 2.6)
    ..line(web, silk, 1.1);
  final dew = Path();
  for (final (x, y) in [
    (-22.0, -44.0),
    (14.0, -46.0),
    (22.0, -12.0),
    (-20.0, 0.0),
    (-31.0, -24.0),
  ]) {
    dew.addOval(Rect.fromCircle(center: Offset(x, y), radius: 1.6));
  }
  ink
    ..fill(dew, const Color(0xFFF4EEFF))
    ..line(lines([14, 5, 14, 30]), silk, 1.2);
  _within(ink, const Offset(14, 46), .72, () => drawSpider(ink));
}

void drawCauldron(StickerInk ink) {
  const iron = Color(0xFF3A3452),
      light = Color(0xFF61598A),
      deep = Color(0xFF231E36);
  const brew = Color(0xFF58BF74), foam = Color(0xFFA9EBB8);
  final pot = Path()
    ..moveTo(-33, -16)
    ..cubicTo(-46, 8, -36, 36, 0, 36)
    ..cubicTo(36, 36, 46, 8, 33, -16)
    ..close();
  _glow(ink, const Offset(0, -34), 52, 0x58BF74);
  ink
    ..line(lines([-23, 30, -28, 42]), deep, 6)
    ..line(lines([23, 30, 28, 42]), deep, 6)
    ..fill(pot, iron)
    ..fill(within(pot, box(29, 8, 26, 70, 0)), deep)
    ..line(curve(-34, -2, -36, 12, -26, 24), light, 4)
    ..line(both(curve(-36, -6, -48, 0, -38, 9)), light, 3)
    ..fill(oval(0, -17, 78, 21), light)
    ..fill(oval(0, -18, 68, 15), deep)
    ..fill(oval(0, -16.6, 63, 11.6), brew)
    ..fill(
      Path()
        ..moveTo(-28, -13)
        ..cubicTo(-28, 4, -26, 12, -22, 12)
        ..cubicTo(-18, 12, -19, 2, -17, -3)
        ..cubicTo(-14, -1, -14, 3, -11, 3)
        ..cubicTo(-8, 3, -9, -6, -8, -11)
        ..close(),
      brew,
    )
    ..fill(oval(-14, -20, 13, 13), foam)
    ..fill(oval(4, -22, 17, 17), brew)
    ..line(curve(-1, -24, 0, -28.6, 5, -28.6), foam, 1.8)
    ..fill(oval(19, -19, 10, 10), foam)
    ..fill(oval(-8, -38, 7, 7), brew)
    ..fill(oval(12, -44, 9, 9), brew)
    ..line(curve(9.4, -45, 10, -47, 12, -47.2), foam, 1.3)
    ..fill(oval(-20, -52, 5, 5), foam)
    ..fill(oval(2, -60, 5.4, 5.4), brew)
    ..fill(oval(24, -58, 4, 4), foam)
    // The ladle.
    ..line(lines([26, -20, 42, -50]), const Color(0xFFB98A3C), 4.4)
    ..line(lines([27.4, -24, 41, -49.6]), const Color(0xFFE3B766), 1.4)
    ..fill(moved(batShape, const Offset(3, 9), scale: .74), light)
    ..line(lines([-30, 51, 24, 45]), const Color(0xFF6E4A3C), 7)
    ..line(lines([-24, 45, 30, 51]), const Color(0xFF8A5E48), 7);
  for (final (x, size) in [
    (-21.0, .8),
    (-6.0, 1.08),
    (10.0, .94),
    (23.0, .7),
  ]) {
    drawFlame(ink, Offset(x, 47), size);
  }
}

void drawGhosts(StickerInk ink) {
  _within(ink, const Offset(-16, 24), .72, () => drawGhost(ink));
  _within(ink, const Offset(12, -28), 1.06, () => drawGhost(ink));
  ink
    ..fill(star(4, 6, 1.8).shift(const Offset(-34, -40)), moonlight)
    ..fill(star(4, 4.6, 1.4).shift(const Offset(36, 34)), moonlight)
    ..fill(oval(24, 50, 2.6, 2.6), moonlight)
    ..fill(oval(-42, -12, 2.6, 2.6), moonlight);
  paintMist(ink.canvas, const Offset(0, 60), 92);
}
