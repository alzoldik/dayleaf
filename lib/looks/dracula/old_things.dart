import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/dracula/castle.dart';
import 'package:dayleaf/looks/dracula/night_things.dart';
import 'package:dayleaf/looks/dracula/shapes.dart';
import 'package:dayleaf/looks/dracula/stickers.dart';

const _lightGold = Color(0xFFF2CC7B);
const _wax = Color(0xFFE0CFAF);
const _iron = Color(0xFF3A3452);
const _ironLight = Color(0xFF7A71A6);
const _glass = Color(0xFFCFC2EE);
const _wood = Color(0xFF6B3A57);
const _woodDeep = Color(0xFF45243F);

void _light(StickerInk ink, Offset at, double radius) => ink.canvas.drawCircle(
  at,
  radius,
  Paint()
    ..shader = Gradient.radial(at, radius, const [
      Color(0x73FFC861),
      Color(0x00FFC861),
    ]),
);

void _within(StickerInk ink, Offset at, double size, void Function() draw) {
  ink.canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(size);
  draw();
  ink.canvas.restore();
}

void drawCandelabra(StickerInk ink) {
  for (final (x, y) in [(-36.0, -46.0), (0.0, -64.0), (36.0, -46.0)]) {
    _light(ink, Offset(x, y), 30);
  }
  final arm = Path()
    ..moveTo(-3, 26)
    ..cubicTo(-30, 26, -38, 16, -36, -6);
  final curl = Path()
    ..moveTo(-16, 23)
    ..cubicTo(-22, 8, -8, 6, -10, 15);
  ink
    ..line(both(arm), deepGold, 5)
    ..line(both(arm.shift(const Offset(-.4, -.8))), _lightGold, 1.6)
    ..line(both(curl), deepGold, 2.6)
    ..fill(
      Path()
        ..moveTo(-26, 66)
        ..quadraticBezierTo(-22, 58, -9, 56)
        ..lineTo(9, 56)
        ..quadraticBezierTo(22, 58, 26, 66)
        ..close(),
      deepGold,
    )
    ..fill(box(0, 67, 56, 5, 2.5), gold)
    ..fill(box(0, 22, 7, 72, 3), gold)
    ..fill(box(-1.6, 22, 1.8, 66, .9), _lightGold)
    ..fill(oval(0, 26, 17, 13), gold)
    ..fill(oval(0, 47, 15, 9), deepGold)
    ..fill(oval(0, 2, 13, 9), deepGold)
    ..fill(oval(-2, 24.4, 6, 4), _lightGold);
  for (final (x, y, tall) in [
    (-36.0, -8.0, 26.0),
    (0.0, -22.0, 32.0),
    (36.0, -8.0, 26.0),
  ]) {
    final top = y - tall;
    ink
      ..fill(box(x, y - tall / 2, 10.4, tall + 4, 2.4), bone)
      ..fill(box(x + 3.4, y - tall / 2, 3.6, tall + 4, 1.4), _wax)
      ..fill(box(x - 4.4, top + 8, 4, 16, 2), bone)
      ..fill(box(x + 4, top + 5, 3.6, 10, 1.8), _wax)
      ..fill(
        Path()
          ..moveTo(x - 11, y - 1)
          ..quadraticBezierTo(x, y + 14, x + 11, y - 1)
          ..close(),
        gold,
      )
      ..fill(box(x, y - 1, 25, 3.6, 1.8), _lightGold)
      ..line(lines([x, top - 1, x, top - 6]), night, 1.8);
    drawFlame(ink, Offset(x, top - 4), .84);
  }
}

void drawRoseUnderGlass(StickerInk ink) {
  final dome = Path()
    ..moveTo(-34, 46)
    ..lineTo(-34, -20)
    ..cubicTo(-34, -66, 34, -66, 34, -20)
    ..lineTo(34, 46)
    ..close();
  _glow(ink, const Offset(0, -16));
  ink
    ..fill(oval(0, 58, 88, 17), _woodDeep)
    ..fill(oval(0, 53, 88, 17), _wood)
    ..fill(oval(0, 48, 76, 13), const Color(0xFF8A5470))
    ..fill(dome, const Color(0x2BE7DCFF));
  _within(ink, const Offset(1, 2), 1.06, () => drawRose(ink));
  final petal = moved(oval(0, 0, 11, 6), Offset.zero, angle: .3);
  ink
    ..fill(petal.shift(const Offset(-20, 46)), blood)
    ..fill(
      moved(petal, const Offset(21, 48), angle: -.8),
      const Color(0xFFDE3850),
    )
    ..fill(moved(petal, const Offset(-22, 22), angle: 1.1, scale: .8), blood)
    ..line(dome, _glass, 1.8)
    ..line(curve(-27, 20, -28, -20, -24, -34), const Color(0xCCFFFFFF), 3)
    ..line(curve(-27, 34, -27, 30, -27, 28), const Color(0xCCFFFFFF), 3)
    ..line(curve(28, 12, 28, -10, 26, -20), const Color(0x66FFFFFF), 1.6)
    ..fill(oval(0, -57, 9, 9), gold)
    ..fill(oval(-1.4, -58.6, 3, 3), _lightGold);
  for (final (x, y, size) in [
    (-15.0, -34.0, 3.6),
    (18.0, 4.0, 4.0),
    (-12.0, 10.0, 3.0),
    (14.0, -40.0, 2.8),
  ]) {
    ink.fill(star(4, size, size * .3).shift(Offset(x, y)), _lightGold);
  }
}

void _glow(StickerInk ink, Offset at) => ink.canvas.drawCircle(
  at,
  58,
  Paint()
    ..shader = Gradient.radial(at, 58, const [
      Color(0x4DEF7A8A),
      Color(0x00EF7A8A),
    ]),
);

void drawSealedLetter(StickerInk ink) {
  const paper = Color(0xFFEBDDBE),
      shade = Color(0xFFCDB88E),
      line = Color(0xFF8A7048);
  ink
    // The letter that looks out.
    ..fill(box(0, -18, 78, 50, 2), const Color(0xFFF7EDD9))
    ..line(lines([-28, -34, 26, -34]), line, 1.3)
    ..line(lines([-28, -27, 28, -27]), line, 1.3)
    ..line(lines([-28, -20, 12, -20]), line, 1.3)
    ..fill(box(0, 12, 90, 56, 3), paper)
    ..fill(lines([-45, 40, 0, 8, 45, 40], close: true), shade)
    ..line(lines([-44, 38.6, 0, 7, 44, 38.6]), line, 1.2)
    ..fill(
      lines([-45, -14, 45, -14, 0, 19], close: true),
      const Color(0xFFF7EDD9),
    )
    ..line(lines([-44, -13, 0, 18.6, 44, -13]), line, 1.2)
    ..fill(oval(1, 17, 25, 24), const Color(0xFF7A0F20))
    ..fill(oval(0, 15.6, 25, 24), blood)
    ..line(oval(0, 15.6, 17, 16.4), const Color(0xFF7A0F20), 1.2)
    ..fill(
      moved(batShape, const Offset(0, 15.4), scale: .4),
      const Color(0xFFF27A8B),
    );
  // A feather to answer with.
  final feather = Path()
    ..moveTo(-1.2, 26)
    ..cubicTo(-10, 4, -9, -20, 3, -36)
    ..cubicTo(11, -20, 9, 4, 1.4, 26)
    ..close();
  Path placed(Path path) =>
      moved(path, const Offset(31, -28), angle: .5, scale: 1.02);
  ink
    ..fill(placed(feather), const Color(0xFF5B4C8C))
    ..fill(
      placed(within(feather, box(6, 0, 11, 80, 0))),
      const Color(0xFF7E6CB4),
    )
    ..line(placed(curve(3, -34, -1, 0, 0, 38)), bone, 1.6)
    ..line(placed(lines([-7, -8, -1, 0])), const Color(0xFF3B3160), 1.3)
    ..line(placed(lines([8, -14, 1, -5])), const Color(0xFF3B3160), 1.3);
}

/// Wrought iron between two pillars, not quite shut.
void drawGate(StickerInk ink) {
  const stone = Color(0xFF6A5C92),
      shade = Color(0xFF463B66),
      light = Color(0xFFA99BD0);
  paintMoon(ink.canvas, const Offset(4, -46), radius: 17);
  final bars = Path();
  for (final (from, to, lean) in [(-26.0, -3.0, 0.0), (3.0, 26.0, 0.0)]) {
    for (var x = from; x <= to + .1; x += (to - from) / 4) {
      final high = -20 - 16 * cos(x / 27 * pi / 2);
      bars
        ..moveTo(x + lean, 62)
        ..lineTo(x + lean, high);
    }
  }
  final arch = Path()
    ..moveTo(-28, -20)
    ..quadraticBezierTo(-14, -36, 0, -36)
    ..quadraticBezierTo(14, -36, 28, -20);
  ink
    ..line(bars, _iron, 3.4)
    ..line(bars.shift(const Offset(-.6, 0)), _ironLight, 1)
    ..line(arch, _iron, 3.6)
    ..line(arch.shift(const Offset(0, 9)), _iron, 2.4)
    ..line(lines([-28, 24, -1.6, 24]), _iron, 3)
    ..line(lines([1.6, 24, 28, 24]), _iron, 3)
    ..line(lines([-28, 56, -1.6, 56]), _iron, 3)
    ..line(lines([1.6, 56, 28, 56]), _iron, 3);
  for (final x in [-20.25, -8.75, 8.75, 20.25]) {
    final high = -21 - 16 * cos(x / 27 * pi / 2);
    ink.fill(
      lines([x - 2.8, high + 3, x, high - 7, x + 2.8, high + 3], close: true),
      _ironLight,
    );
  }
  ink
    ..line(both(oval(-14.5, 37, 13, 13)), _iron, 2.6)
    ..line(
      both(oval(-14.5, 37, 13, 13).shift(const Offset(-.5, -.6))),
      _ironLight,
      .9,
    )
    ..fill(oval(0, 21, 13, 15), deepGold)
    ..fill(oval(-.6, 20, 11, 13), gold)
    ..fill(oval(0, 18.6, 3.4, 3.4), night)
    ..fill(lines([-1, 19, 1, 19, 1.8, 25, -1.8, 25], close: true), night);
  for (final side in [-1.0, 1.0]) {
    final x = side * 39;
    ink
      ..fill(box(x, 24, 21, 80, 1), stone)
      ..fill(box(x - 6.4, 24, 8, 80, 1), shade)
      ..fill(box(x, -17, 26, 6, 1.4), light)
      ..fill(box(x, 63, 26, 7, 1.4), shade);
    final seams = Path();
    for (var y = -4.0; y < 58; y += 12) {
      seams
        ..moveTo(x - 10, y)
        ..lineTo(x + 10, y)
        ..moveTo(x + (y % 24 == 8 ? 4 : -3), y)
        ..relativeLineTo(0, 12);
    }
    ink.line(seams, const Color(0xFF372E50), 1.2);
    // Lamps on both sides.
    _light(ink, Offset(x, -32), 26);
    ink
      ..fill(box(x, -31, 13, 18, 1.6), flame)
      ..fill(oval(x, -30, 6, 10), const Color(0xFFFFF3C4))
      ..line(box(x, -31, 13, 18, 1.6), _iron, 2.2)
      ..line(lines([x, -40, x, -22]), _iron, 1.2)
      ..fill(lines([x - 10, -40, x, -50, x + 10, -40], close: true), _iron)
      ..fill(oval(x, -51, 4, 4), _ironLight);
  }
  drawBats(ink, const [(-10, -56, .34, -.2), (22, -66, .4, .16)]);
  paintMist(ink.canvas, const Offset(0, 66), 100);
}

void drawLantern(StickerInk ink) {
  const metal = Color(0xFF8E7AB8), deep = Color(0xFF4A3F69);
  _light(ink, const Offset(0, 6), 62);
  final body = lines([-21, -20, 21, -20, 27, 36, -27, 36], close: true);
  ink
    ..line(
      Path()
        ..moveTo(0, -40)
        ..cubicTo(-22, -50, -13, -70, 0, -70)
        ..cubicTo(13, -70, 22, -50, 0, -40),
      metal,
      2.8,
    )
    ..fill(body, const Color(0xFFFFB84A))
    ..fill(within(body, oval(0, 12, 38, 52)), const Color(0xFFFFDD8A))
    ..fill(box(0, 25, 13, 22, 2), bone)
    ..fill(box(4.2, 25, 4.4, 22, 1.4), _wax)
    ..line(lines([0, 14, 0, 9]), night, 1.8);
  drawFlame(ink, const Offset(0, 11), .92);
  ink
    ..line(body, deep, 3.6)
    ..line(lines([-8.4, -20, -11, 36]), deep, 2.2)
    ..line(lines([8.4, -20, 11, 36]), deep, 2.2)
    ..fill(
      Path()
        ..moveTo(-28, -18)
        ..quadraticBezierTo(-14, -24, -9, -38)
        ..lineTo(9, -38)
        ..quadraticBezierTo(14, -24, 28, -18)
        ..close(),
      metal,
    )
    ..fill(
      Path()
        ..moveTo(4, -18)
        ..quadraticBezierTo(8, -26, 4, -38)
        ..lineTo(9, -38)
        ..quadraticBezierTo(14, -24, 28, -18)
        ..close(),
      deep,
    )
    ..fill(box(0, -39, 14, 5, 2), deep)
    ..fill(box(0, 39, 64, 8, 2.4), metal)
    ..fill(box(0, 46, 50, 7, 2.4), deep);
  // Moths cannot leave it alone.
  for (final (x, y, angle) in [
    (-41.0, -14.0, .5),
    (40.0, 6.0, -.6),
    (34.0, -40.0, .3),
  ]) {
    final wing = moved(oval(0, 0, 6.4, 9), const Offset(-3.6, -1), angle: -.6);
    ink
      ..fill(
        moved(both(wing), Offset(x, y), angle: angle),
        const Color(0xFFE9DEC8),
      )
      ..line(
        moved(lines([0, -4, 0, 4]), Offset(x, y), angle: angle),
        const Color(0xFF6E5464),
        1.8,
      );
  }
}

void drawSkullOnBooks(StickerInk ink) {
  void book(
    double x,
    double y,
    double width,
    Color cover,
    Color deep, {
    bool turned = false,
  }) {
    ink
      ..fill(box(x, y, width, 15, 2.6), cover)
      ..fill(
        box(x + (turned ? -5 : 5), y, width - 6, 9.4, 1),
        const Color(0xFFEBDDBE),
      )
      ..line(
        lines([x - width / 2 + 14, y - 1.6, x + width / 2 - 14, y - 1.6]),
        const Color(0xFFBFA877),
        .9,
      )
      ..line(
        lines([x - width / 2 + 14, y + 1.6, x + width / 2 - 14, y + 1.6]),
        const Color(0xFFBFA877),
        .9,
      )
      ..fill(
        box(x + (turned ? 1 : -1) * (width / 2 - 5), y, 10, 15, 2.6),
        cover,
      )
      ..fill(box(x + (turned ? 1 : -1) * (width / 2 - 5), y, 10, 2.4, 0), deep)
      ..line(
        lines([x - width / 2 + 2, y + 6.7, x + width / 2 - 2, y + 6.7]),
        deep,
        1.8,
      );
  }

  book(1, 55, 88, const Color(0xFF8E1A2E), const Color(0xFF5A0B1A));
  book(
    -4,
    40,
    76,
    const Color(0xFF3F6B52),
    const Color(0xFF26493A),
    turned: true,
  );
  book(3, 25, 66, const Color(0xFF55457F), const Color(0xFF332858));
  _within(ink, const Offset(2, -14), 1.02, () => drawSkull(ink));
  // A candle that has seen better days.
  _light(ink, const Offset(-30, -8), 24);
  ink
    ..fill(box(-32, 25, 13, 18, 2.4), bone)
    ..fill(box(-28, 25, 4.6, 18, 2), _wax)
    ..fill(box(-37, 26, 4.6, 14, 2.3), bone)
    ..line(lines([-32, 16, -32, 11]), night, 1.8);
  drawFlame(ink, const Offset(-32, 13), .72);
}

void drawHourglass(StickerInk ink) {
  const sand = Color(0xFFE5394F), sandLight = Color(0xFFF4808D);
  Path half(double inset) => Path()
    ..moveTo(-25 + inset, -44 + inset)
    ..lineTo(25 - inset, -44 + inset)
    ..cubicTo(27 - inset, -20, 5 - inset * .3, -8, 3 - inset * .3, 0)
    ..lineTo(-3 + inset * .3, 0)
    ..cubicTo(-5 + inset * .3, -8, -27 + inset, -20, -25 + inset, -44 + inset)
    ..close();
  final upper = half(0), lower = moved(half(0), Offset.zero, angle: pi);
  final high = within(half(3.4), box(0, -10, 60, 34, 0));
  final low = within(
    moved(half(3.4), Offset.zero, angle: pi),
    Path()
      ..moveTo(-40, 46)
      ..lineTo(-24, 34)
      ..quadraticBezierTo(0, 12, 24, 34)
      ..lineTo(40, 46)
      ..close(),
  );
  ink
    ..fill(box(-30, 0, 6, 92, 2), deepGold)
    ..fill(box(30, 0, 6, 92, 2), deepGold)
    ..fill(box(-31, 0, 1.8, 88, .9), _lightGold)
    ..fill(box(29, 0, 1.8, 88, .9), _lightGold)
    ..fill(oval(-30, 0, 10, 12), gold)
    ..fill(oval(30, 0, 10, 12), gold)
    ..fill(upper, const Color(0x4DCFC2EE))
    ..fill(lower, const Color(0x4DCFC2EE))
    ..fill(high, sand)
    ..fill(oval(0, -26.6, 36, 5), sandLight)
    ..fill(low, sand)
    ..line(lines([0, -2, 0, 26]), sand, 2)
    ..line(curve(-12, 30, 0, 18, 12, 30), sandLight, 2)
    ..line(upper, _glass, 2)
    ..line(lower, _glass, 2)
    ..line(curve(-19, -38, -20, -24, -11, -14), const Color(0xD9FFFFFF), 2.6)
    ..line(curve(-19, 38, -20, 28, -14, 20), const Color(0x99FFFFFF), 2.2);
  for (final side in [-1.0, 1.0]) {
    ink
      ..fill(box(0, side * 49, 78, 9, 3), gold)
      ..fill(box(0, side * 49 - 2, 72, 2, 1), _lightGold)
      ..fill(box(0, side * 55.6, 62, 5, 2.4), deepGold);
  }
}

void drawFeast(StickerInk ink) {
  const grape = Color(0xFF7A4FA8),
      light = Color(0xFFA57BD0),
      deep = Color(0xFF55337C);
  _within(ink, const Offset(-15, -8), 1.16, () => drawGoblet(ink));
  final bunch = [
    (12.0, 18.0), (24.0, 16.0), (36.0, 19.0), (18.0, 28.0), (30.0, 28.0), //
    (42.0, 29.0), (24.0, 38.0), (36.0, 39.0), (30.0, 48.0),
  ];
  ink.line(curve(26, 12, 26, 2, 34, -2), const Color(0xFF6E5464), 3);
  final leaf = Path()
    ..moveTo(26, 8)
    ..quadraticBezierTo(8, 8, 6, -4)
    ..quadraticBezierTo(14, -4, 16, -9)
    ..quadraticBezierTo(25, -4, 26, 8)
    ..close();
  ink
    ..fill(leaf, _green)
    ..line(curve(24, 6, 16, 3, 12, -2), const Color(0xFF2C5A3E), 1.3);
  for (final (x, y) in bunch) {
    ink
      ..fill(oval(x, y, 13, 13), deep)
      ..fill(oval(x - .6, y - .8, 11, 11), grape)
      ..fill(oval(x - 2.6, y - 3, 3.4, 3), light);
  }
  // One got away.
  ink
    ..fill(oval(4, 46, 12, 12), deep)
    ..fill(oval(3.4, 45.2, 10.4, 10.4), grape)
    ..fill(oval(1.4, 43, 3.2, 2.8), light);
}

const _green = Color(0xFF4E8A5E);

void drawKeys(StickerInk ink) {
  Path key(List<double> teeth) {
    final bow = without(
      union([
        oval(0, -38, 30, 30),
        oval(-12, -46, 15, 15),
        oval(12, -46, 15, 15),
      ]),
      union([
        oval(0, -36, 13, 13),
        oval(-11.4, -46.6, 6, 6),
        oval(11.4, -46.6, 6, 6),
      ]),
    );
    return union([
      bow,
      box(0, 12, 6.4, 76, 2),
      box(0, -20, 14, 5, 2),
      box(0, -13, 11, 3.6, 1.6),
      for (final y in teeth) box(8, y, 14, 6, 1),
      oval(0, 51, 9, 9),
    ]);
  }

  void put(
    Path path,
    Offset at,
    double angle,
    Color color,
    Color light,
    Color deep,
  ) {
    final own = moved(path, at, angle: angle);
    ink
      ..fill(own.shift(const Offset(1.8, 1.6)), deep)
      ..fill(own, color)
      ..line(moved(lines([-1.4, -10, -1.4, 44]), at, angle: angle), light, 1.4)
      ..line(
        moved(curve(-10, -32, -8, -48, 4, -50), at, angle: angle),
        light,
        1.6,
      );
  }

  const ring = Offset(-4, -48);
  ink.line(oval(ring.dx, ring.dy, 34, 34), _ironLight, 4);
  put(
    key([30, 40]),
    const Offset(16, 6),
    -.36,
    const Color(0xFFA89FC2),
    const Color(0xFFE3DDF0),
    const Color(0xFF5F5680),
  );
  put(key([24, 34, 44]), const Offset(-14, 8), .3, gold, _lightGold, deepGold);
  ink
    ..line(curve(-17, -58, -4, -72, 9, -58), const Color(0xFFB8AEDA), 1.6)
    // A tag, for those who forget.
    ..line(curve(-20, -44, -34, -36, -34, -24), bone, 1.2)
    ..fill(
      moved(box(0, 8, 17, 24, 3), const Offset(-35, -20), angle: .16),
      const Color(0xFFEBDDBE),
    )
    ..fill(
      moved(batShape, const Offset(-36.6, -11), scale: .34, angle: .16),
      blood,
    );
}

/// It is midnight, once more.
void drawClock(StickerInk ink) {
  const face = Color(0xFFF7EDD9);
  final body = Path()
    ..moveTo(-24, -34)
    ..lineTo(-24, -44)
    ..quadraticBezierTo(-22, -66, 0, -70)
    ..quadraticBezierTo(22, -66, 24, -44)
    ..lineTo(24, -34)
    ..close();
  ink
    ..fill(body, _wood)
    ..fill(oval(0, -72, 9, 9), gold)
    ..fill(box(-22, -62, 6, 14, 2), deepGold)
    ..fill(box(22, -62, 6, 14, 2), deepGold)
    ..fill(box(0, -22, 54, 26, 2), _wood)
    ..fill(box(0, 28, 38, 78, 1), _wood)
    ..fill(box(14, 28, 9, 78, 1), _woodDeep)
    ..fill(box(0, 68, 54, 14, 2), _woodDeep)
    ..fill(box(0, 61, 48, 4, 1), const Color(0xFF8A5470))
    ..fill(box(0, -9, 56, 5, 2), _woodDeep)
    ..fill(oval(0, -38, 44, 44), deepGold)
    ..fill(oval(0, -38, 39, 39), face)
    ..line(oval(0, -38, 39, 39), gold, 1.4);
  final marks = Path();
  for (var i = 0; i < 12; i++) {
    final way = Offset.fromDirection(i * pi / 6);
    final from = const Offset(0, -38) + way * (i % 3 == 0 ? 13 : 15);
    final to = const Offset(0, -38) + way * 17;
    marks
      ..moveTo(from.dx, from.dy)
      ..lineTo(to.dx, to.dy);
  }
  final window = Path()
    ..moveTo(-12, 54)
    ..lineTo(-12, 6)
    ..quadraticBezierTo(0, -6, 12, 6)
    ..lineTo(12, 54)
    ..close();
  ink
    ..line(marks, night, 1.6)
    ..line(lines([0, -38, 0, -49]), night, 2.8)
    ..line(lines([0, -38, -1, -53]), blood, 1.6)
    ..fill(oval(0, -38, 4, 4), night)
    ..fill(window, const Color(0xFF231C35))
    ..line(window, gold, 1.6)
    ..line(lines([0, 2, 5, 38]), gold, 1.8)
    ..fill(oval(5.4, 41, 13, 13), deepGold)
    ..fill(oval(4.8, 40, 10, 10), _lightGold)
    ..line(lines([-7, 4, -7, 26]), const Color(0xFFB8AEDA), 1)
    ..fill(box(-7, 29, 4, 10, 1.4), gold);
  drawBats(ink, const [
    (-37, -58, .5, -.24),
    (38, -30, .42, .2),
    (-36, 16, .36, .1),
  ]);
}
