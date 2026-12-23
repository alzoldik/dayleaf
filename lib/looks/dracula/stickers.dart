import 'dart:ui';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/dracula/shapes.dart';

const draculaStickers = [
  Sticker('bat', drawBat),
  Sticker('fangs', drawFangs),
  Sticker('skull', drawSkull),
  Sticker('pumpkin', drawPumpkin),
  Sticker('rose', drawRose),
  Sticker('raven', drawRaven),
  Sticker('potion', drawPotion),
  Sticker('coffin', drawCoffin),
  Sticker('candle', drawCandle),
  Sticker('ghost', drawGhost),
  Sticker('spider', drawSpider),
  Sticker('goblet', drawGoblet),
];

const _dark = Color(0xFF1C1629);

void drawBat(StickerInk ink) => drawFlyingBat(ink, 0);

/// [flap] is 1 with the wings up and -1 with the wings down.
void drawFlyingBat(StickerInk ink, double flap) {
  const shoulder = Offset(-5, -4);
  Path wings(Path path) =>
      both(moved(path.shift(-shoulder), shoulder, angle: flap * .42));
  final wing = Path()
    ..moveTo(-3, -6)
    ..cubicTo(-12, -17, -22, -24, -38, -21)
    ..quadraticBezierTo(-32, -12, -34, 0)
    ..quadraticBezierTo(-27, -4, -23, 7)
    ..quadraticBezierTo(-17, 0, -12, 12)
    ..quadraticBezierTo(-8, 8, -2, 14)
    ..close();
  final ear = lines([-9, -8, -11, -28, -.5, -15], close: true);
  final inner = lines([-7.6, -14, -9, -23, -3.6, -16], close: true);
  ink
    ..fill(wings(wing), violet)
    ..line(wings(curve(-10, -8, -24, -10, -34, 0)), vein, 1.8)
    ..line(wings(curve(-10, -7, -18, -4, -23, 7)), vein, 1.8)
    ..line(wings(curve(-9, -5, -11, 2, -12, 12)), vein, 1.8)
    ..fill(both(ear), night)
    ..fill(both(inner), blood)
    ..fill(oval(0, 10, 21, 30), night)
    ..fill(oval(0, -8, 24, 21), night)
    ..fill(oval(0, 13, 12, 17), violet)
    ..fill(both(oval(-5, -9.6, 7, 7.6)), flame)
    ..fill(both(oval(-4.4, -9.4, 2, 5.8)), night)
    ..line(curve(-5.4, -2.6, 0, .6, 5.4, -2.6), bone, 1.6)
    ..fill(both(lines([-4.6, -2.4, -1.6, -1.4, -3.2, 3], close: true)), bone);
}

void drawFangs(StickerInk ink) {
  final lips = Path()
    ..moveTo(-35, -5)
    ..cubicTo(-26, -12, -19, -25, -9, -23)
    ..quadraticBezierTo(-4, -22, 0, -17)
    ..quadraticBezierTo(4, -22, 9, -23)
    ..cubicTo(19, -25, 26, -12, 35, -5)
    ..cubicTo(27, 13, 14, 26, 0, 26)
    ..cubicTo(-14, 26, -27, 13, -35, -5)
    ..close();
  final open = Path()
    ..moveTo(-27, -5)
    ..cubicTo(-17, -12, -8, -12, 0, -9)
    ..cubicTo(8, -12, 17, -12, 27, -5)
    ..cubicTo(18, 9, 10, 15, 0, 15)
    ..cubicTo(-10, 15, -18, 9, -27, -5)
    ..close();
  final fang = Path()
    ..moveTo(-17, -8)
    ..quadraticBezierTo(-15.5, 6, -11.5, 11)
    ..quadraticBezierTo(-7.6, 5, -6.6, -8)
    ..close();
  ink
    ..fill(lips, blood)
    ..fill(open, const Color(0xFF3B0A16))
    ..fill(within(open, oval(0, 14, 24, 12)), const Color(0xFFE0566A))
    ..fill(within(open, box(0, -8.3, 44, 11.4, 0)), bone)
    ..fill(both(fang), bone);
  for (final x in [-5.6, 0.0, 5.6]) {
    ink.line(lines([x, -9, x, -3.4]), const Color(0xFFCDB99C), 1.2);
  }
  ink
    ..fill(
      Path()
        ..moveTo(11.5, 14)
        ..cubicTo(19, 26, 17, 35, 11.5, 35)
        ..cubicTo(6, 35, 4, 26, 11.5, 14),
      bright,
    )
    ..line(curve(9, 26, 8.4, 30, 11, 31.6), bone, 1.6)
    ..line(curve(-21, 11, -15, 18, -8, 20.6), const Color(0xFFEE7A88), 3)
    ..line(curve(-23, -12, -17, -19, -10, -18.6), const Color(0xFFEE7A88), 2.6);
}

void drawSkull(StickerInk ink) {
  const shade = Color(0xFFD5C3B4), deep = Color(0xFF2A1A2E);
  final head = union([
    oval(0, -10, 58, 50),
    box(0, 12, 38, 28, 10),
    box(0, 22, 27, 20, 6),
  ]);
  final socket = moved(oval(0, 0, 17, 18), const Offset(-12, -4), angle: .2);
  ink
    ..fill(head, bone)
    ..fill(without(head, head.shift(const Offset(-7, -3))), shade)
    ..fill(both(socket), deep)
    ..fill(both(oval(-11.6, -2.6, 6, 6)), bright)
    ..fill(lines([-4.4, 11, 0, 2.6, 4.4, 11, 0, 9], close: true), deep)
    ..line(curve(-13, 18.6, 0, 21, 13, 18.6), deep, 1.8);
  for (final (x, low) in [
    (-8.6, 24.4),
    (-3.0, 25.4),
    (3.0, 25.4),
    (8.6, 24.4),
  ]) {
    ink.line(lines([x, 15.6, x, low]), deep, 1.6);
  }
  ink
    ..line(
      lines([9, -34, 6, -28, 11, -24, 8, -18]),
      const Color(0xFF9C8791),
      1.6,
    )
    ..line(curve(-23, -17, -21, -27, -12, -31), const Color(0xFFFFFFFF), 3);
}

void drawPumpkin(StickerInk ink) {
  const skin = Color(0xFFE9782C), deep = Color(0xFFC25A18);
  const light = Color(0xFFFFCF5C), dark = Color(0xFF3A1710);
  final eyes = both(lines([-19, 2, -13.4, -9, -5.6, 1], close: true))
    ..addPath(lines([-2.6, 7, 0, 2.6, 2.6, 7], close: true), Offset.zero);
  final grin = lines([
    -23, 9, -14, 13.4, -10, 11.4, -6, 15.6, 6, 15.6, 10, 11.4, 14, 13.4, //
    23, 9, 16, 21, 10, 19.4, 6, 25, 0, 21.4, -6, 25, -10, 19.4, -16, 21,
  ], close: true);
  ink
    ..line(curve(0, -18, 0, -29, 9, -33), const Color(0xFF557A3C), 7)
    ..fill(both(oval(-19, 7, 32, 42)), deep)
    ..fill(both(oval(-10, 6, 34, 48)), skin)
    ..fill(oval(0, 6, 21, 50), const Color(0xFFF48F41))
    ..line(eyes, dark, 3.4)
    ..line(grin, dark, 3.4)
    ..fill(eyes, light)
    ..fill(grin, light);
}

void drawRose(StickerInk ink) {
  const deep = Color(0xFF7E1024), petal = Color(0xFFDE3850);
  const green = Color(0xFF3F7F52), dark = Color(0xFF28563A);
  final leaf = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(7, -11, 21, -7)
    ..quadraticBezierTo(14, 7, 0, 0)
    ..close();
  ink
    ..line(curve(1, 6, 9, 22, -3, 39), green, 3.6)
    ..fill(lines([5, 14, 11.4, 12, 6, 18], close: true), green)
    ..fill(lines([2.8, 29, -4, 27.6, 1.6, 33], close: true), green)
    ..fill(moved(leaf, const Offset(4, 25), angle: -.1), green)
    ..fill(moved(leaf, const Offset(4, 20), angle: 2.7, scale: .94), dark)
    ..line(
      moved(curve(2, -1, 9, -5, 16, -6), const Offset(4, 25), angle: -.1),
      dark,
      1.2,
    )
    ..fill(both(lines([0, 9, -13, 7, -8, -1], close: true)), dark)
    ..fill(union([both(oval(-10.6, -17, 27, 30)), oval(0, -10, 20, 12)]), deep)
    ..fill(oval(0, -22, 26, 24), const Color(0xFF9E1730))
    ..fill(
      Path()
        ..moveTo(-22, -19)
        ..cubicTo(-25, 2, -11, 9, 0, 9)
        ..cubicTo(11, 9, 25, 2, 22, -19)
        ..quadraticBezierTo(12, -7, 0, -9)
        ..quadraticBezierTo(-12, -7, -22, -19)
        ..close(),
      blood,
    )
    ..fill(
      Path()
        ..moveTo(-22, -19)
        ..cubicTo(-25, 2, -11, 9, 0, 9)
        ..cubicTo(7, 2, 3, -7, -7, -10)
        ..quadraticBezierTo(-17, -13, -22, -19)
        ..close(),
      petal,
    )
    ..fill(oval(0, -19, 21, 14), deep)
    ..line(curve(-8.4, -20, 0, -29, 8.4, -19.6), petal, 2.6)
    ..line(curve(-5.4, -17, 0, -23.6, 5.4, -17), blood, 2.6)
    ..line(curve(-2.4, -15.6, 1.4, -18.6, 2.8, -14.6), petal, 2)
    ..line(curve(-19, -9, -17, 0, -10, 4), const Color(0xFFF6909E), 2.4);
}

void drawRaven(StickerInk ink) {
  ink
    ..line(lines([-37, 34, 38, 31]), const Color(0xFF6E5464), 5.4)
    ..line(curve(22, 32, 30, 28, 33, 21), const Color(0xFF6E5464), 3)
    ..line(lines([-18, 33, -26, 39]), const Color(0xFF6E5464), 2.6);
  drawBird(ink);
}

/// The raven without its branch: its feet are at the height of 31.
void drawBird(StickerInk ink) {
  const coat = Color(0xFF3B3160), sheen = Color(0xFF5B4C8C);
  const horn = Color(0xFF8C7F96), feet = Color(0xFFB98A3C);
  final body = Path()
    ..moveTo(-24, -20)
    ..cubicTo(-24, -33, -5, -34, -3, -20)
    ..cubicTo(9, -16, 23, -3, 37, 21)
    ..lineTo(27, 18.6)
    ..lineTo(28, 24)
    ..lineTo(17, 18)
    ..cubicTo(9, 24, -7, 24, -13, 14)
    ..cubicTo(-20, 4, -17, -6, -23, -13)
    ..close();
  final wing = Path()
    ..moveTo(-9, -9)
    ..cubicTo(5, -15, 20, 0, 31, 18)
    ..quadraticBezierTo(23, 16, 19, 13)
    ..lineTo(18, 17)
    ..quadraticBezierTo(11, 15, 8, 11)
    ..lineTo(6, 14)
    ..quadraticBezierTo(-9, 8, -9, -9)
    ..close();
  ink
    ..line(lines([-1, 21, -2, 30, -6, 31]), feet, 2.2)
    ..line(lines([6, 20, 6.6, 30, 11, 31]), feet, 2.2)
    ..fill(lines([-22, -26, -40, -16, -22, -14], close: true), horn)
    ..line(lines([-22, -19.4, -37, -16.4]), _dark, 1.2)
    ..fill(body, _dark)
    ..fill(wing, coat)
    ..line(curve(-4, -6, 8, -4, 18, 11), sheen, 1.7)
    ..line(curve(-6, -1, 1, 4, 8, 9), sheen, 1.7)
    ..line(curve(-20, -26, -14, -31, -8, -27), sheen, 2)
    ..fill(lines([-19, -8, -14, 1, -20, -1], close: true), coat)
    ..fill(oval(-15, -21, 7, 7), flame)
    ..fill(oval(-15.4, -21, 3, 3.6), _dark);
}

void drawPotion(StickerInk ink) {
  const glass = Color(0xFFCFC2EE), liquid = Color(0xFF58BF74);
  const bubble = Color(0xFFA9EBB8);
  final body = union([box(0, -13, 14, 26, 3), oval(0, 11, 48, 46)]);
  final filled = within(
    oval(0, 11, 41, 39),
    Path()
      ..moveTo(-30, 6)
      ..quadraticBezierTo(-14, -2, 0, 5)
      ..quadraticBezierTo(14, 12, 30, 4)
      ..lineTo(30, 44)
      ..lineTo(-30, 44)
      ..close(),
  );
  ink
    ..fill(box(0, -32, 11, 11, 3), const Color(0xFF9A6B45))
    ..fill(body, glass)
    ..fill(box(0, -26, 21, 6, 3), const Color(0xFF9D89D6))
    ..fill(filled, liquid)
    ..fill(oval(-8, 17, 8, 8), bubble)
    ..fill(oval(6, 23, 5.4, 5.4), bubble)
    ..fill(oval(6, 12, 4, 4), bubble)
    ..fill(oval(-2, -4, 4, 4), liquid)
    ..fill(oval(2, -12, 3, 3), liquid)
    ..fill(moved(batShape, const Offset(3, 17), scale: .52), night)
    ..line(curve(-15, 0, -20, 9, -16, 19), const Color(0xEEFFFFFF), 3);
}

void drawCoffin(StickerInk ink) {
  const wood = Color(0xFF38203A), fold = Color(0xFF55294A);
  ink
    ..fill(coffinShape(1), wood)
    ..fill(coffinShape(.8), const Color(0xFF6B3A57))
    ..line(lines([-5, -30, -9, 30]), fold, 1.4)
    ..line(lines([5, -30, 9, 30]), fold, 1.4)
    ..line(coffinShape(.8), gold, 1.8)
    ..fill(moved(batShape, const Offset(0, -11), scale: .78), gold)
    ..fill(oval(0, 12, 7, 7), gold)
    ..fill(oval(0, 12, 2.6, 2.6), wood);
}

/// 74 units long at a size of 1.
Path coffinShape(double size) => moved(
  lines([-13, -37, 13, -37, 26, -15, 15, 37, -15, 37, -26, -15], close: true),
  Offset(0, (1 - size) * -2),
  scale: size,
);

void drawCandle(StickerInk ink) {
  const shade = Color(0xFFE0CFAF);
  ink
    ..line(oval(27, 20, 14, 14), deepGold, 4)
    ..fill(oval(0, 27, 54, 14), deepGold)
    ..fill(oval(0, 24.6, 42, 9), gold)
    ..fill(
      Path()
        ..moveTo(-11, 24)
        ..lineTo(-11, -9)
        ..quadraticBezierTo(-10, -14, -5, -13)
        ..quadraticBezierTo(0, -9, 5, -13)
        ..quadraticBezierTo(11, -15, 11, -8)
        ..lineTo(11, 24)
        ..quadraticBezierTo(0, 28, -11, 24),
      bone,
    )
    ..fill(box(7.4, 7, 7, 34, 3), shade)
    ..fill(box(-12, 2, 6, 20, 3), bone)
    ..fill(box(11.6, -2, 5.6, 14, 2.8), bone)
    ..fill(box(-4, 0, 5, 16, 2.5), shade)
    ..line(lines([0, -11, 0, -19]), night, 2.4);
  drawFlame(ink, const Offset(0, -17), 1);
}

/// It stands on [at].
void drawFlame(StickerInk ink, Offset at, double size) => ink
  ..fill(
    moved(
      Path()
        ..moveTo(1, -23)
        ..cubicTo(13, -11, 9, 0, 0, 0)
        ..cubicTo(-9, 0, -11, -11, 1, -23)
        ..close(),
      at,
      scale: size,
    ),
    const Color(0xFFF7942A),
  )
  ..fill(
    moved(
      Path()
        ..moveTo(.6, -14)
        ..cubicTo(6, -8, 5, -1.6, 0, -1.6)
        ..cubicTo(-5, -1.6, -5.6, -8, .6, -14)
        ..close(),
      at,
      scale: size,
    ),
    const Color(0xFFFFE9A0),
  );

void drawGhost(StickerInk ink) {
  const sheet = Color(0xFFF3EEF9), shade = Color(0xFFC6B9E2);
  final body = union([
    Path()
      ..moveTo(-24, 29)
      ..cubicTo(-21, 8, -26, -36, 0, -36)
      ..cubicTo(26, -36, 20, 6, 25, 22)
      ..quadraticBezierTo(28, 32, 37, 31)
      ..quadraticBezierTo(28, 42, 15, 33)
      ..quadraticBezierTo(8, 27, 2, 34)
      ..quadraticBezierTo(-5, 41, -12, 32)
      ..quadraticBezierTo(-17, 26, -24, 29)
      ..close(),
    moved(oval(0, 0, 11, 24), const Offset(-24, -1), angle: .75),
    moved(oval(0, 0, 11, 24), const Offset(23, -6), angle: -.95),
  ]);
  ink
    ..fill(body, sheet)
    ..fill(without(body, body.shift(const Offset(-6, -3))), shade)
    ..fill(
      both(moved(oval(0, 0, 8, 13), const Offset(-7.6, -14), angle: .12)),
      night,
    )
    ..fill(both(oval(-6.4, -17, 2.6, 3.6)), sheet)
    ..fill(oval(0, 3, 9, 13), night)
    ..fill(oval(0, 6.4, 6, 5), blood)
    ..line(curve(-15, -20, -13, -28, -6, -31), const Color(0xFFFFFFFF), 2.6);
}

void drawSpider(StickerInk ink) {
  const legs = Color(0xFF3B3160);
  ink.line(lines([0, -40, 0, -14]), const Color(0xFFCFC2EE), 1.5);
  for (final (y, kneeX, kneeY, footX, footY) in [
    (-7.0, -16.0, -26.0, -31.0, -16.0),
    (-4.0, -23.0, -14.0, -38.0, 2.0),
    (0.0, -23.0, -2.0, -36.0, 20.0),
    (3.0, -18.0, 9.0, -25.0, 34.0),
  ]) {
    ink.line(both(lines([-6, y, kneeX, kneeY, footX, footY])), legs, 3.4);
  }
  ink
    ..fill(oval(0, 12, 33, 35), _dark)
    ..fill(oval(0, -8, 21, 18), legs)
    ..fill(lines([-6, 4, 6, 4, -6, 21, 6, 21], close: true), blood)
    ..line(curve(-12.6, 16, -13, 7, -8.6, 3.4), const Color(0xFF6E5DA3), 2.4)
    ..fill(both(oval(-4.4, -9, 5, 5.6)), bright)
    ..fill(both(oval(-8, -12, 2.6, 2.6)), bright)
    ..fill(both(lines([-4, -1.6, -1, -1.4, -2.2, 3.4], close: true)), bone);
}

void drawGoblet(StickerInk ink) {
  const light = Color(0xFFF2CC7B);
  final cup = Path()
    ..moveTo(-23, -28)
    ..cubicTo(-23, -5, -13, 6, -4, 7)
    ..lineTo(4, 7)
    ..cubicTo(13, 6, 23, -5, 23, -28)
    ..close();
  ink
    ..fill(oval(0, 34, 40, 10), deepGold)
    ..fill(
      Path()
        ..moveTo(-17, 33)
        ..quadraticBezierTo(-4, 29, -3.6, 6)
        ..lineTo(3.6, 6)
        ..quadraticBezierTo(4, 29, 17, 33)
        ..close(),
      gold,
    )
    ..fill(oval(0, 14, 16, 8), light)
    ..fill(cup, gold)
    ..fill(within(cup, box(17, -10, 16, 44, 0)), deepGold)
    ..fill(oval(0, -28, 46, 13), light)
    ..fill(oval(0, -27.4, 38, 8.6), blood)
    ..line(curve(-12, -28.6, -4, -31, 6, -30), const Color(0xFFEE7A88), 1.8)
    ..fill(
      Path()
        ..moveTo(9, -24)
        ..lineTo(9, -9)
        ..quadraticBezierTo(12.4, -4, 15, -9)
        ..lineTo(15.6, -25)
        ..close(),
      blood,
    )
    ..fill(moved(sided(4, 6), const Offset(-1, -10)), blood)
    ..line(moved(sided(4, 6), const Offset(-1, -10)), light, 1.4)
    ..fill(oval(-13, -13, 5.4, 6.4), const Color(0xFF7B5FC0))
    ..line(curve(-18.4, -20, -17, -9, -11, -2), const Color(0xFFFFF3D0), 2.4);
}
