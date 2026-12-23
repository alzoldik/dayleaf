import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/oldtime/shapes.dart';

const oldtimeStickers = [
  Sticker('radio', drawRadio),
  Sticker('tea', drawTea),
  Sticker('tram', drawTram),
  Sticker('tarboosh', drawTarboosh),
  Sticker('cassette', drawCassette),
  Sticker('oud', drawOud),
  Sticker('gramophone', drawGramophone),
  Sticker('telephone', drawTelephone),
  Sticker('kanaka', drawKanaka),
  Sticker('lantern', drawLantern),
  Sticker('felucca', drawFelucca),
  Sticker('television', drawTelevision),
];

void drawRadio(StickerInk ink) {
  ink
    ..line(lines([17, -16, 33, -37]), smoke, 2.6)
    ..fill(oval(33.4, -37.4, 5, 5), brick)
    ..wire(
      Path()
        ..moveTo(-24, -16)
        ..lineTo(-24, -25)
        ..quadraticBezierTo(-24, -30, -19, -30)
        ..lineTo(5, -30)
        ..quadraticBezierTo(10, -30, 10, -25)
        ..lineTo(10, -16),
      coffee,
      4,
    )
    ..fill(box(-21, 30, 9, 5, 1.6), coffee)
    ..fill(box(21, 30, 9, 5, 1.6), coffee)
    ..fill(box(0, 6, 72, 45, 8), tealShade)
    ..fill(box(0, 5, 72, 43, 8), teal)
    ..fill(box(0, 5.4, 62, 34, 5), cream)
    ..fill(oval(-14, 5.4, 30, 30), tealShade)
    ..fill(oval(-14, 5.4, 24, 24), straw);
  for (final y in [-2.6, 1.4, 5.4, 9.4, 13.4]) {
    final half = sqrt(144 - pow(y - 5.4, 2)) - 2.4;
    ink.line(lines([-14 - half, y, -14 + half, y]), tealShade, 1.6);
  }
  ink
    ..fill(box(17, -2.6, 23, 12, 2), const Color(0xFFFFFDF2))
    ..line(lines([8.6, -5, 25.6, -5]), coffee, 1);
  for (var x = 9.0; x < 26; x += 3.2) {
    ink.line(lines([x, -4, x, -1.6]), coffee, 1);
  }
  ink
    ..line(lines([18.4, -7, 18.4, 2]), brick, 1.8)
    ..fill(oval(11, 13.4, 10, 10), mustard)
    ..fill(oval(24, 13.4, 10, 10), mustard)
    ..line(lines([11, 13.4, 11, 10]), coffee, 1.6)
    ..line(lines([24, 13.4, 26.4, 11]), coffee, 1.6);
}

void drawTea(StickerInk ink) {
  final glass = Path()
    ..moveTo(-18, -21)
    ..cubicTo(-12, -8, -11, 4, -15, 22)
    ..quadraticBezierTo(0, 29, 15, 22)
    ..cubicTo(11, 4, 12, -8, 18, -21)
    ..close();
  final tea = Path()
    ..moveTo(-14.6, -12)
    ..quadraticBezierTo(0, -8, 14.6, -12)
    ..cubicTo(10, 2, 10, 8, 12.6, 20)
    ..quadraticBezierTo(0, 25.4, -12.6, 20)
    ..cubicTo(-10, 8, -10, 2, -14.6, -12)
    ..close();
  ink
    ..line(curve(-7, -26, -13, -32, -6, -38), const Color(0xFF8FB3AA), 2.8)
    ..line(curve(4, -26, -2, -32, 5, -38), const Color(0xFF8FB3AA), 2.8)
    ..fill(oval(0, 26, 60, 15), const Color(0xFFD9B777))
    ..fill(oval(0, 24.6, 60, 14), cream)
    ..line(oval(0, 24.7, 48, 9.4), brick, 1.8)
    ..line(lines([9, -4, 21, -34]), const Color(0xFFA9A08E), 3)
    ..fill(glass, const Color(0xFFD5E9E2))
    ..fill(tea, const Color(0xFFA33B14))
    ..fill(oval(0, -12, 29, 6.4), const Color(0xFFC9632B))
    ..fill(
      Path()
        ..moveTo(-6, -13)
        ..quadraticBezierTo(-6, -24, 5, -23)
        ..quadraticBezierTo(6, -13, -6, -13),
      const Color(0xFF5F9A4C),
    )
    ..line(curve(-6, -13, -1, -17, 3, -21), const Color(0xFF3C6D33), 1.2)
    ..line(curve(-8.4, -5, -6.6, 6, -8.6, 16), const Color(0xCCFFFFFF), 2.8);
}

void drawTram(StickerInk ink) {
  final body = box(0, 1, 74, 40, 8);
  ink
    ..line(lines([-2, -22, 14, -37]), coffee, 2.4)
    ..line(lines([6, -37.4, 22, -37.4]), coffee, 2.4)
    ..line(lines([-37, 31, 37, 31]), smoke, 3)
    ..fill(box(0, -20.4, 56, 6, 3), coffee)
    ..fill(oval(-19, 23, 15, 15), coffee)
    ..fill(oval(18, 23, 15, 15), coffee)
    ..fill(oval(-19, 23, 5, 5), mustard)
    ..fill(oval(18, 23, 5, 5), mustard)
    ..fill(body, cream)
    ..fill(
      within(body, Path()..addRect(const Rect.fromLTRB(-40, 5, 40, 30))),
      brick,
    )
    ..fill(box(0, 4.6, 74, 3, 0), mustard);
  for (final x in [-26.0, -12.0, 2.0]) {
    ink
      ..fill(box(x, -6.6, 11, 13, 2.4), teal)
      ..line(lines([x - 3, -4, x + 1.6, -10]), tealLight, 1.8);
  }
  ink
    ..fill(box(19, 2, 14, 34, 2.4), tealShade)
    ..fill(box(19, -5, 9, 13, 1.8), tealLight)
    ..line(lines([23.6, 6, 23.6, 11]), mustard, 1.8)
    ..fill(oval(-33, 13, 5.4, 6.4), const Color(0xFFFFE08A))
    ..fill(box(-10, 13.6, 17, 8, 2), cream)
    ..line(lines([-15, 13.6, -5, 13.6]), coffee, 2);
}

void drawTarboosh(StickerInk ink) {
  ink
    ..fill(
      Path()
        ..moveTo(-18, -21)
        ..lineTo(18, -21)
        ..lineTo(26, 21)
        ..quadraticBezierTo(0, 32, -26, 21)
        ..close(),
      const Color(0xFFB92B25),
    )
    ..fill(
      Path()
        ..moveTo(7, -21)
        ..lineTo(18, -21)
        ..lineTo(26, 21)
        ..quadraticBezierTo(18, 25.4, 11, 26.6)
        ..close(),
      brickShade,
    )
    ..fill(oval(0, -21, 36, 10), const Color(0xFFD5503F))
    ..line(curve(-14, -11, -17, 4, -18.6, 16), const Color(0xFFE07A68), 3)
    ..fill(oval(0, -22.6, 6, 4), coffee)
    ..wire(
      Path()
        ..moveTo(0, -23)
        ..cubicTo(10, -31, 27, -28, 25, -12),
      coffee,
      2.8,
    )
    ..fill(box(25, -10, 8, 6, 2), coffee);
  for (final (x, end) in [
    (22.0, 19.0),
    (24.0, 23.0),
    (26.0, 27.0),
    (28.0, 31.0),
  ]) {
    ink.line(lines([x, -8, end, 11]), coffee, 2.4);
  }
}

void drawCassette(StickerInk ink) {
  ink
    ..fill(box(0, 0, 74, 48, 6), bakelite)
    ..fill(box(0, -4, 63, 31, 3), cream)
    ..fill(box(0, -14, 63, 5, 0), brick)
    ..fill(box(0, -9.6, 63, 3.6, 0), mustard)
    ..fill(box(0, -6, 63, 3.6, 0), teal)
    ..fill(box(0, 3.4, 42, 13, 6.5), bakelite);
  for (final x in [-13.0, 13.0]) {
    ink
      ..fill(oval(x, 3.4, 10, 10), cream)
      ..fill(star(6, 4.4, 2.8).shift(Offset(x, 3.4)), bakelite);
  }
  ink
    ..fill(box(0, 3.4, 11, 7, 1), const Color(0xFFB78A55))
    ..fill(
      lines([-22, 24, -18, 14.6, 18, 14.6, 22, 24], close: true),
      const Color(0xFF5E5245),
    )
    ..fill(oval(-9, 20, 3, 3), bakelite)
    ..fill(oval(9, 20, 3, 3), bakelite);
  for (final (x, y) in [
    (-34.0, -20.6),
    (34.0, -20.6),
    (-34.0, 20.6),
    (34.0, 20.6),
  ]) {
    ink.fill(oval(x, y, 2.6, 2.6), const Color(0xFFA69A87));
  }
}

void drawOud(StickerInk ink) {
  Path turned(Path path) =>
      moved(path, const Offset(-3, 3), angle: .62, scale: .92);
  Path body(double grow) => moved(
    Path()
      ..moveTo(0, -20)
      ..cubicTo(10, -13, 24, -1, 24, 13)
      ..cubicTo(24, 30, 11, 36, 0, 36)
      ..cubicTo(-11, 36, -24, 30, -24, 13)
      ..cubicTo(-24, -1, -10, -13, 0, -20),
    Offset(0, 9 * (1 - grow)),
    scale: grow,
  );
  ink
    ..fill(
      turned(lines([-4, -44, 4, -44, 17, -46, 16, -51, -4, -49], close: true)),
      coffee,
    )
    ..line(turned(lines([5, -52, 5, -42])), mustard, 2.4)
    ..line(turned(lines([11, -53, 11, -43])), mustard, 2.4)
    ..fill(turned(body(1)), walnut)
    ..fill(turned(body(.87)), pine)
    ..fill(turned(box(0, -28, 8, 36, 1.4)), walnutShade)
    ..fill(turned(oval(0, 7, 17, 17)), coffee)
    ..line(turned(oval(0, 7, 21, 21)), walnut, 1.8)
    ..line(turned(oval(0, 7, 9, 9)), pine, 1.4)
    ..fill(turned(box(0, 26, 20, 4.4, 1)), walnutShade);
  for (final x in [-2.7, -.9, .9, 2.7]) {
    ink.line(turned(lines([x, -46, x, 25])), cream, .8);
  }
}

void drawGramophone(StickerInk ink) {
  // The horn: a bell that opens to the left, on a neck that bends down.
  Path bell(double size) => moved(
    oval(0, 0, 27 * size, 45 * size),
    const Offset(-15, -17),
    angle: -.56,
  );
  final cone = Path()
    ..moveTo(-26.6, -36)
    ..cubicTo(-6, -30, 8, -20, 21, -10)
    ..lineTo(16, -2)
    ..cubicTo(8, -4, 2, -3, -3.4, 1.6)
    ..close();
  ink
    ..line(
      Path()
        ..moveTo(17, -7)
        ..cubicTo(26, -2, 24, 8, 12, 10),
      brass,
      6,
    )
    ..fill(cone, brass)
    ..line(curve(-14, -31, 4, -20, 16, -9), brassShade, 1.4)
    ..fill(bell(1), mustard)
    ..fill(bell(.8), brassShade);
  // The petals inside of the bell.
  for (var i = 0; i < 8; i++) {
    final way = i * pi / 4;
    final rim =
        const Offset(-15, -17) +
        Offset(
          cos(way) * 10.8 * cos(-.56) - sin(way) * 18 * sin(-.56),
          cos(way) * 10.8 * sin(-.56) + sin(way) * 18 * cos(-.56),
        );
    ink.line(lines([-9, -14, rim.dx, rim.dy]), mustard, 1.4);
  }
  ink
    ..fill(oval(-9, -14, 7, 8), coffee)
    ..line(lines([31, 26, 38, 26, 38, 18]), smoke, 2.6)
    ..fill(oval(38, 16, 6, 6), brick)
    ..fill(oval(-4, 12.6, 40, 7), coffee)
    ..fill(oval(-4, 12, 11, 2.6), brick)
    ..line(lines([14, 5, 4, 11]), smoke, 2.4)
    ..fill(box(2, 17, 60, 5, 2), walnutShade)
    ..fill(box(2, 26.6, 54, 16, 2), walnut)
    ..fill(box(2, 35, 60, 4, 1.6), walnutShade)
    ..fill(tentStar(5.4).shift(const Offset(2, 26.6)), mustard)
    ..fill(sided(4, 3).shift(const Offset(-14, 26.6)), pine)
    ..fill(sided(4, 3).shift(const Offset(18, 26.6)), pine);
}

void drawTelephone(StickerInk ink) {
  final body = Path()
    ..moveTo(-13, -10)
    ..lineTo(13, -10)
    ..cubicTo(17, 6, 24, 14, 31, 22)
    ..quadraticBezierTo(34, 32, 27, 32)
    ..lineTo(-27, 32)
    ..quadraticBezierTo(-34, 32, -31, 22)
    ..cubicTo(-24, 14, -17, 6, -13, -10)
    ..close();
  final handset = Path()
    ..moveTo(-38, -10)
    ..cubicTo(-39, -34, 39, -34, 38, -10)
    ..lineTo(36.6, -5)
    ..quadraticBezierTo(29, -1, 21.4, -5)
    ..lineTo(20, -12)
    ..cubicTo(10, -19, -10, -19, -20, -12)
    ..lineTo(-21.4, -5)
    ..quadraticBezierTo(-29, -1, -36.6, -5)
    ..close();
  ink
    ..fill(both(box(9.4, -13, 5, 9, 1.6)), brass)
    ..fill(body, bakelite)
    ..fill(box(0, 30.6, 60, 4.6, 2), brass)
    ..line(curve(-23, 20, -16, 11, -13.6, 2), const Color(0xFF7D6F5E), 2.4)
    ..fill(oval(0, 13, 33, 31), brass)
    ..fill(oval(0, 13, 28, 26), cream);
  for (var i = 0; i < 10; i++) {
    final at =
        const Offset(0, 13) +
        Offset(cos(.5 + i * .54) * 10, sin(.5 + i * .54) * 9.2);
    ink.fill(oval(at.dx, at.dy, 4.6, 4.4), bakelite);
  }
  ink
    ..fill(oval(0, 13, 8.6, 8), brick)
    ..fill(handset, const Color(0xFF4A3F34))
    ..line(both(lines([35.4, -8.6, 22.6, -8.6])), brass, 2)
    ..line(curve(-24, -21, 0, -29.6, 24, -21), const Color(0xFF8A7B68), 2.2);
}

void drawKanaka(StickerInk ink) {
  final pot = Path()
    ..moveTo(-23, -14)
    ..quadraticBezierTo(-15, -9, -17, -3)
    ..cubicTo(-31, 5, -31, 22, -22, 31)
    ..quadraticBezierTo(-6, 35, 10, 31)
    ..cubicTo(19, 22, 19, 5, 5, -3)
    ..quadraticBezierTo(3, -9, 11, -14)
    ..close();
  ink
    ..line(curve(-13, -21, -19, -28, -11, -36), const Color(0xFF8FB3AA), 2.8)
    ..line(curve(-1, -21, -7, -28, 1, -36), const Color(0xFF8FB3AA), 2.8)
    ..line(lines([8, -9, 22, -16]), brassShade, 5)
    ..line(lines([22, -16, 39, -25]), walnutShade, 7)
    ..fill(oval(39.6, -25.4, 6, 6), brass)
    ..fill(pot, brass)
    ..fill(
      Path()
        ..moveTo(1, -3)
        ..cubicTo(12, 7, 11, 22, 3, 32)
        ..quadraticBezierTo(8, 31.6, 10, 31)
        ..cubicTo(19, 22, 19, 5, 5, -3)
        ..close(),
      brassShade,
    )
    ..line(curve(-23, 9, -26, 17, -21, 25), const Color(0xFFF3CE7E), 3)
    ..fill(oval(-6, -14, 34, 8.4), walnutShade)
    ..fill(oval(-6, -13.6, 27, 5), const Color(0xFFB07A43))
    ..line(curve(-13, -13.4, -6, -11.6, 0, -13.6), cream, 1.4);
  for (var x = -17.0; x < 4; x += 6.6) {
    ink.fill(sided(4, 3).shift(Offset(x, 14 + (x + 6).abs() * -.05)), cream);
  }
}

void drawLantern(StickerInk ink) {
  Path pane(List<double> points) => lines(points, close: true);
  ink
    ..line(oval(0, -36, 7.4, 7.4), brass, 2.6)
    ..fill(box(0, -30.4, 7, 5, 1), brass)
    ..fill(
      Path()
        ..moveTo(-15, -13)
        ..cubicTo(-15, -22, -4, -21, 0, -30)
        ..cubicTo(4, -21, 15, -22, 15, -13)
        ..close(),
      mustard,
    )
    ..line(curve(-6, -14, -5, -20, -.6, -25), brassShade, 1.4)
    ..line(curve(6, -14, 5, -20, .6, -25), brassShade, 1.4)
    ..fill(box(0, -11.6, 37, 5, 1.6), brass)
    ..fill(pane([-16, -9, 16, -9, 22, 7, 14, 25, -14, 25, -22, 7]), brassShade)
    ..fill(
      pane([-15, -7.4, -9, -7.4, -11, 7, -8.6, 23.4, -13, 23.4, -19.6, 7]),
      teal,
    )
    ..fill(
      pane([15, -7.4, 9, -7.4, 11, 7, 8.6, 23.4, 13, 23.4, 19.6, 7]),
      brick,
    )
    ..fill(
      pane([-6.6, -7.4, 6.6, -7.4, 8.4, 7, 6.2, 23.4, -6.2, 23.4, -8.4, 7]),
      const Color(0xFFFFD56B),
    )
    ..fill(tentStar(5).shift(const Offset(0, 7)), brick)
    ..fill(oval(0, 7, 3, 3), cream)
    ..line(lines([-16.6, -2, -13.4, 4]), tealLight, 1.8)
    ..line(lines([13.4, -3, 15.6, 3]), const Color(0xFFF2A48E), 1.8)
    ..fill(box(0, 27, 33, 5, 1.6), brass)
    ..fill(pane([-12, 30, 12, 30, 16, 36, -16, 36]), mustard);
}

void drawFelucca(StickerInk ink) {
  final sail = Path()
    ..moveTo(6, -38)
    ..cubicTo(24, -24, 31, -8, 31, 11)
    ..quadraticBezierTo(6, 7, -24, 13)
    ..close();
  ink
    ..fill(oval(-23, -21, 17, 17), mustard)
    ..line(lines([1, 18, 1, -26]), walnutShade, 3)
    ..fill(sail, cream)
    ..line(curve(16, -28, 12, -8, 17, 6), straw, 1.8)
    ..line(curve(-7, -14, -2, -2, 0, 7), straw, 1.8)
    ..fill(lines([5, -8, 12, -8, 12, 0, 5, 0], close: true), brick)
    ..line(lines([7, -40, -26, 13]), walnut, 3)
    ..fill(
      Path()
        ..moveTo(-34, 15)
        ..quadraticBezierTo(0, 23, 35, 12)
        ..quadraticBezierTo(29, 30, 16, 30)
        ..lineTo(-18, 30)
        ..quadraticBezierTo(-29, 29, -34, 15)
        ..close(),
      walnut,
    )
    ..line(curve(-29, 20.4, 0, 27, 29.6, 18), cream, 2.4)
    ..line(
      Path()
        ..moveTo(-37, 33)
        ..quadraticBezierTo(-28, 28, -19, 33)
        ..quadraticBezierTo(-10, 38, 0, 33)
        ..quadraticBezierTo(10, 28, 19, 33)
        ..quadraticBezierTo(28, 38, 37, 33),
      teal,
      4,
    );
}

void drawTelevision(StickerInk ink) {
  ink
    ..line(lines([-2, -18, -18, -38]), smoke, 2.4)
    ..line(lines([4, -18, 19, -37]), smoke, 2.4)
    ..fill(oval(-18.6, -38.4, 4.6, 4.6), brick)
    ..fill(oval(19.6, -37.4, 4.6, 4.6), brick)
    ..fill(oval(1, -19, 18, 9), bakelite)
    ..line(lines([-22, 26, -27, 37]), walnutShade, 4)
    ..line(lines([22, 26, 27, 37]), walnutShade, 4)
    ..fill(box(0, 5, 74, 46, 6), walnut)
    ..fill(box(0, 5, 68, 40, 4), pine)
    ..fill(box(-9.6, 5, 45, 34, 9), walnutShade)
    ..fill(box(-9.6, 5, 40, 29, 8), const Color(0xFF9FBDB4))
    // A test card.
    ..fill(oval(-9.6, 5, 21, 21), cream)
    ..fill(within(oval(-9.6, 5, 21, 21), box(-9.6, 1.4, 30, 4, 0)), coffee)
    ..fill(within(oval(-9.6, 5, 21, 21), box(-9.6, 8.4, 30, 4, 0)), brick)
    ..line(curve(-26, -3, -25, -7, -20, -8), const Color(0xCCFFFFFF), 2.2)
    ..fill(oval(24, -6, 9.6, 9.6), mustard)
    ..fill(oval(24, 6, 7.6, 7.6), mustard)
    ..line(lines([24, -6, 24, -9.6]), coffee, 1.6)
    ..line(lines([24, 6, 26, 4.2]), coffee, 1.4);
  for (final y in [14.0, 17.4, 20.8]) {
    ink.line(lines([19.4, y, 28.6, y]), walnutShade, 1.6);
  }
}
