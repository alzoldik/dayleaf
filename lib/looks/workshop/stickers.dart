import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/workshop/shapes.dart';

const workshopStickers = [
  Sticker('motorbike', drawMotorbike),
  Sticker('gamepad', drawGamepad),
  Sticker('dumbbell', drawDumbbell),
  Sticker('football', drawFootball),
  Sticker('flame', drawBlaze),
  Sticker('helmet', drawHelmet),
  Sticker('trophy', drawTrophy),
  Sticker('gear', drawGear),
  Sticker('headphones', drawHeadphones),
  Sticker('glove', drawGlove),
  Sticker('compass', drawCompass),
  Sticker('bolt', drawBolt),
];

const _glass = Color(0xFF5D9CC4);

void drawMotorbike(StickerInk ink) {
  const back = Offset(-23, 17), front = Offset(25, 17);
  for (final wheel in [back, front]) {
    ink
      ..line(oval(wheel.dx, wheel.dy, 25, 25), coal, 6.4)
      ..line(oval(wheel.dx, wheel.dy, 17, 17), steel, 2)
      ..fill(oval(wheel.dx, wheel.dy, 7, 7), orange);
    for (var i = 0; i < 3; i++) {
      final way = Offset.fromDirection(i * pi / 3 + .3, 8);
      ink.line(
        lines([
          wheel.dx - way.dx, wheel.dy - way.dy, //
          wheel.dx + way.dx, wheel.dy + way.dy,
        ]),
        steelShade,
        1.2,
      );
    }
  }
  ink
    ..line(lines([14, -18, 25, 17]), steelShade, 4.6)
    ..line(lines([-23, 17, -4, 12]), steelShade, 4)
    ..line(lines([-18, -8, -5, 12, 12, -14]), iron, 4)
    ..fill(box(-1, 9, 25, 16, 5), steelShade)
    ..fill(oval(-5, 11, 9, 9), iron)
    ..fill(oval(6, 11, 6, 6), iron)
    ..fill(moved(box(4, -3, 13, 13, 2), Offset.zero, angle: .16), steel);
  for (final y in [-6.0, -2.6, .8]) {
    ink.line(lines([-2.4, y, 11, y + 2]), iron, 1.4);
  }
  ink
    ..line(curve(6, 5, 13, 21, -4, 21), steelLight, 3.4)
    ..line(lines([-4, 21, -30, 19]), steelLight, 5)
    ..line(lines([-31, 18, -25, 18.4]), iron, 2)
    // Seat, tank and lamp.
    ..fill(
      Path()
        ..moveTo(-5, -10)
        ..quadraticBezierTo(-16, -14, -26, -12)
        ..quadraticBezierTo(-35, -14, -37, -20)
        ..quadraticBezierTo(-40, -12, -31, -6)
        ..lineTo(-6, -4)
        ..close(),
      iron,
    )
    ..fill(
      Path()
        ..moveTo(-6, -7)
        ..cubicTo(-9, -21, 3, -26, 11, -23)
        ..cubicTo(19, -21, 20, -13, 17, -8)
        ..quadraticBezierTo(5, -3, -6, -7)
        ..close(),
      orange,
    )
    ..line(curve(-2, -13, 6, -18, 15, -14), chalk, 3)
    ..line(lines([14, -17, 17, -29, 8, -31]), coal, 3.4)
    ..fill(oval(23, -15, 13, 13), iron)
    ..fill(oval(25, -15, 9, 10), amber)
    ..line(curve(13, 5, 23, -5, 38, 7), orange, 3.6)
    ..fill(box(-37, -10, 6, 5, 1.6), const Color(0xFFD33F2B));
}

void drawGamepad(StickerInk ink) {
  final body = Path()
    ..moveTo(-20, -18)
    ..quadraticBezierTo(0, -14, 20, -18)
    ..cubicTo(32, -19, 36, -4, 38, 13)
    ..cubicTo(39, 26, 28, 28, 22, 18)
    ..quadraticBezierTo(18, 11, 11, 11)
    ..lineTo(-11, 11)
    ..quadraticBezierTo(-18, 11, -22, 18)
    ..cubicTo(-28, 28, -39, 26, -38, 13)
    ..cubicTo(-36, -4, -32, -19, -20, -18)
    ..close();
  ink
    ..line(both(lines([24, -19, 16, -19.4])), orange, 4.4)
    ..fill(body, iron)
    ..fill(box(0, -6, 20, 10, 3), const Color(0xFF48535B))
    ..fill(box(0, -12.4, 20, 2, 1), orange)
    ..fill(box(-22, -5, 14, 4.8, 1.4), steel)
    ..fill(box(-22, -5, 4.8, 14, 1.4), steel);
  for (final (x, y, color) in const [
    (22.0, -11.4, amber),
    (28.4, -5.0, orange),
    (22.0, 1.4, steel),
    (15.6, -5.0, _glass),
  ]) {
    ink.fill(oval(x, y, 5.4, 5.4), color);
  }
  ink
    ..fill(both(oval(11, 6, 13, 13)), coal)
    ..fill(both(oval(11, 5.4, 8.4, 8.4)), const Color(0xFF66727A))
    ..line(curve(-33, 2, -32, -11, -24, -14), const Color(0xFF596770), 2);
}

void drawFootball(StickerInk ink) {
  const radius = 32.0;
  final ball = oval(0, 0, radius * 2, radius * 2);
  Offset at(double r, double angle) => Offset.fromDirection(-pi / 2 + angle, r);
  Path to(Offset a, Offset b) => lines([a.dx, a.dy, b.dx, b.dy]);
  ink
    ..fill(ball, chalk)
    ..fill(
      without(ball, oval(-5, -5, radius * 2, radius * 2)),
      const Color(0xFFD3D5D1),
    )
    ..fill(sided(5, 11.6), iron);
  for (var i = 0; i < 5; i++) {
    final way = i * 2 * pi / 5;
    ink
      ..fill(
        within(
          ball,
          Path()..addPolygon([
            at(21, way),
            at(26.4, way + .4),
            at(37, way + .34),
            at(37, way - .34),
            at(26.4, way - .4),
          ], true),
        ),
        iron,
      )
      ..line(to(at(11.6, way), at(21, way)), iron, 2)
      ..line(to(at(26.4, way + .4), at(26.4, way + 2 * pi / 5 - .4)), iron, 2);
  }
}

void drawDumbbell(StickerInk ink) {
  Path turned(Path path) => moved(path, Offset.zero, angle: -.42);
  ink.fill(turned(box(0, 0, 44, 7.6, 3)), steel);
  for (final side in [-1.0, 1.0]) {
    ink
      ..fill(turned(box(side * 34, 0, 6, 13, 2)), steel)
      ..fill(turned(box(side * 26.6, 0, 9.6, 29, 3.4)), orange)
      ..fill(turned(box(side * 16.6, 0, 10.4, 41, 3.8)), iron)
      ..line(
        turned(lines([side * 14.4, -15, side * 14.4, 15])),
        const Color(0xFF596770),
        2,
      )
      ..line(
        turned(lines([side * 24.6, -9.6, side * 24.6, 9.6])),
        const Color(0xFFFFA067),
        2,
      );
  }
  for (final x in [-6.0, -2.0, 2.0, 6.0]) {
    ink.line(turned(lines([x, -2.8, x, 2.8])), const Color(0xFF7F8B91), 1.4);
  }
}

void drawBlaze(StickerInk ink) {
  ink
    ..fill(
      Path()
        ..moveTo(2, -39)
        ..cubicTo(7, -26, 25, -17, 27, 6)
        ..cubicTo(29, 27, 14, 37, 0, 37)
        ..cubicTo(-16, 37, -29, 26, -27, 7)
        ..cubicTo(-26, -4, -19, -9, -17, -19)
        ..cubicTo(-11, -16, -9, -11, -9, -6)
        ..cubicTo(1, -14, 5, -26, 2, -39)
        ..close(),
      const Color(0xFFE2431E),
    )
    ..fill(
      Path()
        ..moveTo(5, -20)
        ..cubicTo(7, -8, 19, -2, 19, 13)
        ..cubicTo(19, 27, 9, 33, 0, 33)
        ..cubicTo(-11, 33, -20, 26, -19, 13)
        ..cubicTo(-18, 7, -15, 3, -13, -2)
        ..cubicTo(-10, 1, -8, 4, -7, 7)
        ..cubicTo(1, 1, 6, -8, 5, -20)
        ..close(),
      orange,
    )
    ..fill(
      Path()
        ..moveTo(2, -1)
        ..cubicTo(4, 8, 12, 10, 11, 20)
        ..cubicTo(10, 28, 5, 31, 0, 31)
        ..cubicTo(-7, 31, -12, 26, -11, 19)
        ..cubicTo(-10, 14, -7, 12, -6, 8)
        ..cubicTo(-3, 11, -3, 13, -2, 15)
        ..cubicTo(2, 11, 3, 6, 2, -1)
        ..close(),
      amber,
    )
    ..fill(
      Path()
        ..moveTo(1, 14)
        ..cubicTo(3, 19, 6, 20, 5, 25)
        ..cubicTo(4, 29, -4, 29, -5, 24)
        ..cubicTo(-5, 20, 0, 19, 1, 14)
        ..close(),
      const Color(0xFFFFF0B8),
    )
    ..line(curve(-23, 9, -23, 17, -18, 23), const Color(0xFFFF8E66), 2.6);
}

void drawHelmet(StickerInk ink) {
  final shell = Path()
    ..moveTo(-28, 20)
    ..cubicTo(-39, -9, -26, -35, 2, -35)
    ..cubicTo(25, -35, 34, -19, 34, -4)
    ..lineTo(37, 13)
    ..quadraticBezierTo(37, 24, 26, 25)
    ..lineTo(-18, 28)
    ..quadraticBezierTo(-26, 28, -28, 20)
    ..close();
  final visor = Path()
    ..moveTo(6, -18)
    ..quadraticBezierTo(20, -19, 31, -14)
    ..quadraticBezierTo(35.6, -5, 35, 4)
    ..quadraticBezierTo(22, 7, 9, 5)
    ..quadraticBezierTo(-1, 2, 6, -18)
    ..close();
  ink
    ..fill(shell, orange)
    ..line(
      Path()
        ..moveTo(-28.6, 2)
        ..cubicTo(-28, -16, -16, -28, 4, -28.6),
      chalk,
      6,
    )
    ..line(
      Path()
        ..moveTo(-19.6, 4)
        ..cubicTo(-19, -10, -10, -19.6, 0, -21),
      iron,
      2.4,
    )
    ..fill(visor, coal)
    ..fill(
      lines([13, -15.4, 20, -15.6, 14, 2.6, 9.6, 1.6], close: true),
      _glass,
    )
    ..fill(
      lines([22.6, -15.2, 25, -14.8, 19, 3.4, 16.8, 3.2], close: true),
      _glass,
    )
    ..line(lines([20, 13.6, 30, 12.6]), coal, 2.4)
    ..line(lines([20.6, 18.6, 30, 17.6]), coal, 2.4)
    ..line(lines([-19, 26.6, 26, 23.6]), iron, 4)
    ..fill(oval(5, -5, 7.4, 7.4), steel);
}

void drawTrophy(StickerInk ink) {
  const light = Color(0xFFFFDC79);
  final cup = Path()
    ..moveTo(-21, -34)
    ..lineTo(21, -34)
    ..cubicTo(21, -8, 13, 4, 4, 8)
    ..lineTo(-4, 8)
    ..cubicTo(-13, 4, -21, -8, -21, -34)
    ..close();
  ink
    ..line(
      both(
        Path()
          ..moveTo(20, -27)
          ..cubicTo(38, -30, 36, -8, 14, -5),
      ),
      amberShade,
      5,
    )
    ..fill(lines([-4, 7, 4, 7, 7, 20, -7, 20], close: true), amberShade)
    ..fill(cup, amber)
    ..fill(within(cup, box(15, -14, 14, 50, 0)), amberShade)
    ..fill(box(0, -34, 48, 6, 3), light)
    ..fill(box(0, 20, 22, 5, 2), amber)
    ..fill(lines([-17, 24, 17, 24, 21, 37, -21, 37], close: true), iron)
    ..fill(box(0, 31, 18, 6, 1.4), steel)
    ..fill(star(5, 9, 4).shift(const Offset(-1, -15)), chalk)
    ..line(curve(-15.4, -27, -15, -14, -10, -6), const Color(0xFFFFF0C2), 3);
}

void drawGear(StickerInk ink) {
  const middle = Offset(-9, 8), grip = Offset(4, -1);
  final tool = moved(spannerShape, grip, angle: .72, scale: .98);
  ink
    ..fill(gearShape(25, hole: 15).shift(middle), amber)
    ..line(oval(middle.dx, middle.dy, 26, 26), amberShade, 2)
    ..line(tool, iron, 3.4)
    ..fill(tool, steel)
    ..line(moved(lines([0, -8, 0, 16]), grip, angle: .72), steelShade, 2.4);
}

void drawHeadphones(StickerInk ink) {
  final band = Path()
    ..moveTo(-27, 10)
    ..cubicTo(-31, -42, 31, -42, 27, 10);
  final cup = box(0, 0, 17, 33, 7);
  ink
    ..wire(band, iron, 8)
    ..wire(
      Path()
        ..moveTo(-20, -15)
        ..cubicTo(-13, -31, 13, -31, 20, -15),
      const Color(0xFF596770),
      2.4,
    )
    ..line(both(lines([27, -4, 27.4, 6])), steel, 4.4)
    ..fill(
      both(
        moved(
          box(-6, 0, 12, 29, 5),
          const Offset(-20, 16),
          angle: .08,
        ).shift(const Offset(5, 0)),
      ),
      coal,
    )
    ..fill(both(moved(cup, const Offset(-28, 16), angle: .08)), orange)
    ..fill(
      both(moved(oval(0, 0, 8, 16), const Offset(-30, 16), angle: .08)),
      const Color(0xFFBF4710),
    )
    ..line(
      both(
        moved(curve(-5, -11, -6, 0, -5, 6), const Offset(-28, 14), angle: .08),
      ),
      const Color(0xFFFFA067),
      2,
    );
}

void drawGlove(StickerInk ink) {
  const red = Color(0xFFDB3B22),
      deep = Color(0xFFA82513),
      light = Color(0xFFF4816B);
  Path turned(Path path) => moved(path, const Offset(1, -1), angle: .24);
  final fist = Path()
    ..moveTo(-15, 12)
    ..cubicTo(-29, 2, -31, -33, -5, -36)
    ..cubicTo(17, -39, 29, -26, 27, -9)
    ..cubicTo(26, 1, 21, 7, 17, 12)
    ..close();
  final thumb = Path()
    ..moveTo(-15, 11)
    ..cubicTo(-33, 6, -37, -14, -27, -19)
    ..cubicTo(-18, -23, -17, -11, -8, -9)
    ..cubicTo(1, -6, -2, 6, -7, 11)
    ..close();
  ink
    ..fill(turned(box(1, 24, 38, 23, 5)), chalk)
    ..fill(turned(box(1, 24, 38, 8, 0)), orange)
    ..line(turned(lines([-16, 14, 19, 14])), deep, 4)
    ..fill(turned(fist), red)
    ..fill(turned(within(fist, box(21, -12, 18, 60, 0))), deep)
    ..fill(turned(thumb), red)
    ..line(
      turned(
        Path()
          ..moveTo(-19.6, -21)
          ..cubicTo(-14, -21, -14, -11, -7, -9)
          ..cubicTo(0, -7, 0, 3, -5, 10),
      ),
      deep,
      2.2,
    )
    ..line(turned(curve(-13, -26, -5, -33, 6, -32)), light, 3.6)
    ..line(turned(lines([13, 20, 13, 28])), iron, 2);
}

void drawCompass(StickerInk ink) {
  const face = Color(0xFFF7F1E0);
  const middle = Offset(0, 5);
  ink
    ..line(oval(0, -33, 11, 11), amberShade, 3.4)
    ..fill(box(0, -26, 9, 8, 2), amberShade)
    ..fill(oval(0, 5, 62, 62), amberShade)
    ..fill(oval(-.8, 4, 59, 59), amber)
    ..fill(oval(0, 5, 48, 48), iron)
    ..fill(oval(0, 5, 45, 45), face);
  final marks = Path(), small = Path();
  for (var i = 0; i < 24; i++) {
    final way = Offset.fromDirection(i * pi / 12);
    final from = middle + way * (i % 6 == 0 ? 15.6 : 18.6),
        to = middle + way * 20.6;
    (i % 6 == 0 ? marks : small)
      ..moveTo(from.dx, from.dy)
      ..lineTo(to.dx, to.dy);
  }
  Path turned(Path path) => moved(path, middle, angle: .62);
  ink
    ..line(marks, iron, 2.4)
    ..line(small, steelShade, 1.1)
    ..fill(turned(lines([-4.4, 0, 0, -18, 4.4, 0], close: true)), orange)
    ..fill(turned(lines([-4.4, 0, 0, 18, 4.4, 0], close: true)), steelShade)
    ..fill(
      turned(lines([0, 0, 0, -18, 4.4, 0], close: true)),
      const Color(0xFFBF4710),
    )
    ..fill(oval(0, 5, 5.4, 5.4), iron)
    ..line(curve(-25, -4, -20, -18, -7, -21.6), const Color(0xFFFFE9AE), 2.4);
}

void drawBolt(StickerInk ink) => ink
  ..fill(sided(6, 36, from: 0), iron)
  ..line(sided(6, 29.6, from: 0), orange, 3)
  ..fill(
    lines([5, -26, -15, 4, -2.4, 4, -7, 26, 16, -7, 3, -7], close: true),
    amber,
  )
  ..fill(
    lines([5, -26, -15, 4, -9, 4, 4, -19], close: true),
    const Color(0xFFFFDC79),
  );
