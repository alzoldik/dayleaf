import 'dart:math';

import 'package:flutter/painting.dart';

import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/oldtime/press_ink.dart';
import 'package:dayleaf/looks/oldtime/shapes.dart';
import 'package:dayleaf/looks/oldtime/stickers.dart';
import 'package:dayleaf/shared/language.dart';

const _steel = Color(0xFFCFCDBD);

void drawRadioPrint(PressInk ink) => ink.sticker(drawRadio, 0, 0);

void drawTeaPrint(PressInk ink) => ink.sticker(drawTea, 0, 0);

/// A gentleman, or all that was needed to be one.
void drawEffendi(PressInk ink) {
  final moustache = Path()
    ..moveTo(0, 25)
    ..cubicTo(6, 18, 15, 19, 20, 26)
    ..cubicTo(25, 30, 31, 27, 33, 20)
    ..cubicTo(37, 34, 22, 41, 10, 35)
    ..quadraticBezierTo(4, 32, 0, 29)
    ..close();
  ink
    ..line(
      Path()
        ..moveTo(38, 10)
        ..cubicTo(38, -5, 54, -5, 53, 10)
        ..lineTo(48, 66),
      walnut,
      5,
    )
    ..fill(box(48, 65, 6, 6, 1), mustard, 1.1)
    ..sticker(drawTarboosh, -2, -34, 1.06)
    ..fill(both(oval(14, 8, 23, 23)), tealLight, 2)
    ..thin(both(curve(5, 3, 9, -1, 14, -.6)), 1.1)
    ..thin(curve(-3, 6, 0, 3, 3, 6), 2)
    ..fill(both(moustache), coffee)
    ..fill(both(lines([2, 54, 20, 45, 20, 64], close: true)), brick, 1.6)
    ..fill(box(0, 54.6, 9, 10, 2.4), brickShade);
}

void drawPocketWatch(PressInk ink) {
  const middle = Offset(4, 18);
  // Its chain.
  const from = Offset(4, -33), bend = Offset(-20, -62), to = Offset(-50, -30);
  for (var i = 0; i < 13; i++) {
    final t = i / 12, u = 1 - t;
    final at = from * (u * u) + bend * (2 * u * t) + to * (t * t);
    final along = (bend - from) * (2 * u) + (to - bend) * (2 * t);
    ink.thin(
      moved(
        oval(0, 0, i.isEven ? 7.4 : 6, i.isEven ? 4.4 : 1.4),
        at,
        angle: along.direction,
      ),
      1.5,
    );
  }
  final long = Path(), short = Path();
  for (var i = 0; i < 60; i++) {
    final way = Offset.fromDirection(i * pi / 30);
    if (i % 15 == 0) continue;
    final a = middle + way * (i % 5 == 0 ? 24.6 : 27.4), b = middle + way * 29;
    (i % 5 == 0 ? long : short)
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy);
  }
  ink
    ..thin(oval(4, -29, 14, 12), 2.6)
    ..fill(box(4, -21.4, 11, 8, 2), brass)
    ..fill(oval(4, 18, 78, 78), mustard, 1.8)
    ..fill(oval(4, 18, 64, 64), cream, 1.4)
    ..thin(long, 1.7)
    ..thin(short, .7);
  for (final (number, x, y) in const [
    ('١٢', 0.0, -22.6),
    ('٣', 23.0, 0.0),
    ('٦', 0.0, 23.0),
    ('٩', -23.0, 0.0),
  ]) {
    final text = leafText(
      number,
      TextStyle(
        fontFamily: 'Rakkas',
        fontSize: 12.5,
        height: 1,
        color: ink.sheet.isDark ? ink.paper : ink.ink,
      ),
      language: Language.arabic,
    );
    text.paint(
      ink.canvas,
      middle + Offset(x - text.width / 2, y - text.height / 2),
    );
  }
  // Ten past ten, as in every shop window.
  final dark = ink.sheet.isDark ? ink.paper : ink.ink;
  ink.canvas
    ..drawPath(lines([4, 18, -8.6, 9]), pen(dark, 3))
    ..drawPath(lines([4, 18, 20.6, 7]), pen(dark, 2.1))
    ..drawPath(lines([4, 18, 4, 34]), pen(brick, 1.1));
  ink.fill(oval(4, 18, 6, 6), brick, 1.1);
}

void drawGramophonePrint(PressInk ink) =>
    ink.sticker(drawGramophone, 0, 0, 1.3);

void drawRecord(PressInk ink) {
  Path turned(Path path) => moved(path, const Offset(13, 0), angle: .07);
  ink
    ..fill(turned(box(0, 0, 86, 86, 2)), mustard, 1.7)
    ..fill(turned(box(0, 0, 86, 13, 0).shift(const Offset(0, -28))), brick, 1.2)
    ..fill(turned(tentStar(19).shift(const Offset(27, 14))), cream, 1.3)
    ..fill(turned(tentStar(10).shift(const Offset(27, 14))), teal, 1.2)
    ..fill(oval(-14, 5, 82, 82), coffee, 1.8);
  final grooves = Path();
  for (final size in [72.0, 64.0, 56.0, 48.0, 40.0]) {
    grooves
      ..addArc(
        Rect.fromCenter(
          center: const Offset(-14, 5),
          width: size,
          height: size,
        ),
        -2.6,
        1.1,
      )
      ..addArc(
        Rect.fromCenter(
          center: const Offset(-14, 5),
          width: size,
          height: size,
        ),
        .5,
        1.1,
      );
  }
  ink.canvas.drawPath(grooves, pen(const Color(0x8CF6E9C8), .8));
  ink
    ..fill(oval(-14, 5, 30, 30), brick, 1.3)
    ..fill(star(5, 8, 3.4).shift(const Offset(-14, 5)), cream, 1)
    ..fill(oval(-14, 5, 3.6, 3.6), coffee, 1);
}

void drawCoffeeSet(PressInk ink) {
  ink
    ..sticker(drawKanaka, -9, -12, 1.14)
    ..fill(oval(26, 47, 50, 12), cream)
    ..thin(oval(26, 46.6, 36, 7), .9)
    ..line(
      Path()
        ..moveTo(41, 27)
        ..cubicTo(52, 25, 50, 39, 38, 38),
      cream,
      4.4,
    )
    ..fill(
      Path()
        ..moveTo(9, 21)
        ..lineTo(43, 21)
        ..quadraticBezierTo(42, 38, 34, 45)
        ..lineTo(18, 45)
        ..quadraticBezierTo(10, 38, 9, 21)
        ..close(),
      cream,
      1.6,
    )
    ..fill(oval(26, 21, 34, 8.6), walnutShade);
  for (final x in [16.6, 26.0, 35.4]) {
    ink.fill(sided(4, 4.2).shift(Offset(x, 34)), x == 26 ? teal : brick, 1);
  }
}

void drawBackgammon(PressInk ink) {
  Path turned(Path path) => moved(path, Offset.zero, angle: -.06);
  ink.fill(turned(box(0, 0, 108, 88, 5)), walnut, 1.8);
  final dark = Path(), light = Path();
  for (final side in [-26.0, 26.0]) {
    ink.fill(turned(box(side, 0, 46, 76, 1.6)), pine, 1.4);
    for (var i = 0; i < 6; i++) {
      final x = side - 23 + 46 / 6 * (i + .5);
      for (final way in [1.0, -1.0]) {
        ((i + (way > 0 ? 0 : 1)).isEven ? dark : light).addPath(
          turned(
            lines([
              x - 3.4, -37 * way, x + 3.4, -37 * way, x, -6 * way, //
            ], close: true),
          ),
          Offset.zero,
        );
      }
    }
  }
  ink
    ..fill(dark, walnutShade, .9)
    ..fill(light, cream, .9)
    ..fill(turned(box(0, 0, 5, 82, 1)), walnutShade, 1.2);
  void stack(double x, double y, int count, Color color) {
    for (var i = 0; i < count; i++) {
      final at = Offset(x, y - y.sign * i * 6.8);
      ink.fill(turned(oval(at.dx, at.dy, 7.4, 7.4)), color, 1.1);
    }
  }

  stack(-45.2, -33, 4, cream);
  stack(-14.5, -33, 2, coffee);
  stack(45.2, -33, 3, coffee);
  stack(14.5, -33, 3, cream);
  stack(-45.2, 33, 4, coffee);
  stack(-22.2, 33, 2, cream);
  stack(37.5, 33, 4, cream);
  stack(14.5, 33, 2, coffee);
  for (final (x, y, angle, dots) in const [
    (20.0, -1.0, .3, 6),
    (36.0, 3.0, -.4, 5),
  ]) {
    Path die(Path path) => moved(path, Offset(x, y), angle: angle);
    ink.fill(die(box(0, 0, 10, 10, 2.4)), cream, 1.3);
    final eyes = Path();
    for (final (dx, dy) in [
      (-2.6, -2.6),
      (2.6, 2.6),
      (-2.6, 2.6),
      (2.6, -2.6),
      if (dots == 6) ...[(-2.6, 0.0), (2.6, 0.0)] else (0.0, 0.0),
    ]) {
      eyes.addOval(Rect.fromCircle(center: Offset(dx, dy), radius: .95));
    }
    ink.canvas.drawPath(die(eyes), fill(coffee));
  }
}

void drawTelephonePrint(PressInk ink) => ink
  ..thin(
    Path()
      ..moveTo(-34, 38)
      ..cubicTo(-50, 40, -44, 54, -56, 53)
      ..cubicTo(-66, 52, -62, 38, -57, 44),
    2,
  )
  ..sticker(drawTelephone, 4, 0, 1.3);

void drawTelevisionPrint(PressInk ink) =>
    ink.sticker(drawTelevision, 0, 0, 1.3);

/// The paraffin stove, with the water for tea on it.
void drawPrimus(PressInk ink) {
  final flames = Path();
  for (final (x, size) in const [
    (-12.0, .9),
    (-4.0, 1.15),
    (4.4, 1.15),
    (12.4, .9),
  ]) {
    flames.addPath(
      moved(
        Path()
          ..moveTo(-4, 0)
          ..quadraticBezierTo(-5, -6, 0, -13)
          ..quadraticBezierTo(5, -6, 4, 0)
          ..close(),
        Offset(x, 7),
        scale: size,
      ),
      Offset.zero,
    );
  }
  ink
    ..line(lines([-31, 42, -24, -6]), smoke, 4)
    ..line(lines([31, 42, 24, -6]), smoke, 4)
    ..fill(flames, const Color(0xFFE9762B), 1.2)
    ..fill(box(0, 9.6, 34, 7, 3), coffee)
    ..fill(box(0, 20, 9, 16, 1), brass)
    ..line(lines([5, 20, 17, 18]), smoke, 3.4)
    ..fill(oval(19, 17.6, 7, 7), brick)
    ..line(lines([26, 44, 45, 38]), smoke, 4.4)
    ..fill(oval(46, 37.6, 7, 7), brick)
    ..fill(box(0, 43, 62, 29, 13), brass, 1.8)
    ..fill(box(0, 32, 26, 5, 2), brassShade)
    ..thin(curve(-24, 40, -23, 34, -16, 33.4), 2)
    ..fill(tentStar(6.4).shift(const Offset(0, 45)), cream, 1)
    ..fill(box(0, -7.6, 64, 4.6, 2), smoke);
  // The pot is blue enamel, and somebody dropped it once.
  ink
    ..wire(
      Path()
        ..moveTo(-15, -40)
        ..cubicTo(-14, -62, 14, -62, 15, -40),
      coffee,
      3.4,
    )
    ..fill(
      Path()
        ..moveTo(20, -26)
        ..quadraticBezierTo(32, -28, 35, -42)
        ..lineTo(41, -40)
        ..quadraticBezierTo(39, -22, 22, -14)
        ..close(),
      teal,
    )
    ..fill(
      Path()
        ..moveTo(-17, -39)
        ..lineTo(17, -39)
        ..cubicTo(30, -30, 28, -16, 22, -10)
        ..lineTo(-22, -10)
        ..cubicTo(-28, -16, -30, -30, -17, -39)
        ..close(),
      teal,
      1.7,
    )
    ..fill(box(0, -40.6, 38, 5, 2.4), tealShade)
    ..fill(oval(0, -46, 7, 7), brick)
    ..tint(oval(-15, -19, 7, 5), coffee)
    ..thin(curve(-20, -22, -20, -30, -13, -34), 1.6);
}

void drawFulPot(PressInk ink) {
  ink
    ..fill(oval(-40, 38, 36, 36), pine, 1.6)
    ..tint(oval(-46, 31, 10, 5), walnut)
    ..tint(oval(-34, 44, 8, 4), walnut)
    ..line(lines([5, -34, 23, -66]), smoke, 4.4)
    ..thin(curve(23, -66, 27, -72, 31, -66), 2)
    ..fill(
      Path()
        ..moveTo(-15, -38)
        ..lineTo(15, -38)
        ..lineTo(11, -22)
        ..cubicTo(43, -12, 46, 32, 27, 50)
        ..quadraticBezierTo(0, 57, -27, 50)
        ..cubicTo(-46, 32, -43, -12, -11, -22)
        ..close(),
      const Color(0xFFCB7A45),
      1.8,
    )
    ..tint(
      Path()
        ..moveTo(6, -21)
        ..cubicTo(26, -10, 28, 30, 10, 53)
        ..quadraticBezierTo(22, 52, 27, 50)
        ..cubicTo(46, 32, 43, -12, 11, -22)
        ..close(),
      clayShade,
    )
    ..fill(oval(0, -38, 33, 9), walnutShade)
    ..fill(box(0, -23, 25, 4.6, 2), brass)
    ..thin(curve(-30, 26, -36, 6, -23, -8), 2.2);
  // A bowl of it, with oil and half a lemon.
  ink
    ..fill(oval(31, 37, 45, 13), clayShade, 1.5)
    ..fill(
      Path()
        ..moveTo(8.6, 38)
        ..quadraticBezierTo(12, 58, 24, 60)
        ..lineTo(38, 60)
        ..quadraticBezierTo(50, 58, 53.4, 38)
        ..quadraticBezierTo(31, 50, 8.6, 38)
        ..close(),
      cream,
      1.6,
    )
    ..thin(curve(12, 47, 31, 58, 50, 47), 1.6)
    ..fill(oval(42, 32, 13, 11), mustard, 1.2);
  for (final (x, y, angle) in const [
    (19.0, 38.0, .3),
    (26.0, 40.0, -.5),
    (31.0, 36.4, .6),
    (24.0, 34.6, 0.0),
  ]) {
    ink.fill(moved(oval(0, 0, 7, 4.6), Offset(x, y), angle: angle), walnut, 1);
  }
}

void drawOudPrint(PressInk ink) => ink.sticker(drawOud, 0, 0, 1.36);

void drawTabla(PressInk ink) {
  Path turned(Path path) => moved(path, const Offset(-2, 2), angle: .26);
  final body = Path()
    ..moveTo(-29, -34)
    ..cubicTo(-26, -8, -14, 4, -11, 18)
    ..quadraticBezierTo(-12, 36, -22, 48)
    ..quadraticBezierTo(0, 56, 22, 48)
    ..quadraticBezierTo(12, 36, 11, 18)
    ..cubicTo(14, 4, 26, -8, 29, -34)
    ..close();
  ink.fill(turned(body), teal, 1.8);
  // Pearl in rows, as wide as the drum is there.
  for (final (y, half, count) in const [
    (-20.0, 23.0, 6),
    (-8.0, 17.0, 5),
    (42.0, 16.0, 5),
  ]) {
    for (var i = 0; i < count; i++) {
      final x = -half + half * 2 * (i + .5) / count;
      ink.fill(
        turned(sided(4, 5).shift(Offset(x, y))),
        const [cream, brick, mustard][i % 3],
        1,
      );
    }
  }
  final sound = Path();
  for (final (angle, from, to) in const [
    (-2.02, 57.0, 65.0),
    (-1.57, 53.0, 65.0),
    (-1.12, 57.0, 65.0),
  ]) {
    final way = Offset.fromDirection(angle);
    sound
      ..moveTo(way.dx * from, way.dy * from + 4)
      ..lineTo(way.dx * to, way.dy * to + 4);
  }
  ink
    ..fill(turned(box(0, 16, 27, 6, 2)), brass, 1.4)
    ..fill(turned(box(0, -31, 64, 9, 4)), brass, 1.6)
    ..fill(turned(oval(0, -36, 62, 15)), cream, 1.7)
    ..thin(turned(oval(0, -36, 46, 9)), .9)
    ..thin(turned(sound), 1.8);
}

void drawTypewriter(PressInk ink) {
  final written = Path();
  for (final (y, from, to) in const [
    (-46.0, -18.0, 18.0),
    (-40.0, -20.0, 14.0),
    (-34.0, -20.0, 19.0),
    (-28.0, -20.0, 4.0),
  ]) {
    written.addPath(lines([from, y, to, y]), Offset.zero);
  }
  final body = Path()
    ..moveTo(-35, -10)
    ..lineTo(35, -10)
    ..cubicTo(38, 4, 44, 12, 51, 34)
    ..quadraticBezierTo(53, 45, 45, 45)
    ..lineTo(-45, 45)
    ..quadraticBezierTo(-53, 45, -51, 34)
    ..cubicTo(-44, 12, -38, 4, -35, -10)
    ..close();
  ink
    ..fill(box(0, -36, 52, 50, 1), cream, 1.5)
    ..fill(box(0, -54, 22, 4, 0), brick, .9)
    ..thin(written, 1.1)
    ..line(lines([-46, -15, -56, -30]), smoke, 3.4)
    ..fill(box(0, -15, 94, 11, 5), coffee, 1.6)
    ..fill(both(box(49, -15, 7, 15, 2)), mustard, 1.4)
    ..fill(body, tealShade, 1.8)
    ..fill(
      Path()
        ..moveTo(-24, -5)
        ..lineTo(24, -5)
        ..quadraticBezierTo(18, 9, 0, 9)
        ..quadraticBezierTo(-18, 9, -24, -5)
        ..close(),
      coffee,
      1.4,
    );
  final hammers = Path();
  for (var i = -4; i <= 4; i++) {
    hammers.addPath(
      lines([i * 1.2, 6.6 - i * i * .1, i * 4.6, -3.4]),
      Offset.zero,
    );
  }
  ink.canvas.drawPath(hammers, pen(const Color(0xB3F6E9C8), 1));
  for (final (row, (y, half)) in const [
    (16.4, 31.0),
    (24.6, 34.0),
    (32.8, 37.0),
  ].indexed) {
    for (var i = 0; i < 9; i++) {
      ink.fill(
        oval(-half + half * 2 * i / 8 + (row.isOdd ? 1.6 : 0), y, 6, 6),
        i == 8 && row == 0 ? brick : cream,
        1,
      );
    }
  }
  ink.fill(box(0, 40.4, 46, 4.4, 2), cream, 1);
}

void drawLetter(PressInk ink) {
  Path turned(Path path) => moved(path, const Offset(-2, -6), angle: -.11);
  final red = Path(), blue = Path();
  for (var i = 0; i < 12; i++) {
    final x = -48.0 + i * 8.4;
    for (final (top, bottom) in const [(-32.0, -28.0), (28.0, 32.0)]) {
      (i.isEven ? red : blue).addPath(
        lines([
          x + 2, top, x + 6.4, top, x + 4.4, bottom, x, bottom, //
        ], close: true),
        Offset.zero,
      );
    }
  }
  final stampArea = Rect.fromCenter(
    center: const Offset(34, -12),
    width: 22,
    height: 26,
  );
  ink
    ..fill(turned(box(0, 0, 104, 68, 2)), cream, 1.7)
    ..tint(turned(red), brick)
    ..tint(turned(blue), indigo)
    ..thin(turned(lines([-38, 2, 6, 2])), 1.2)
    ..thin(turned(lines([-38, 10, 0, 10])), 1.2)
    ..thin(turned(lines([-38, 18, -8, 18])), 1.2)
    ..fill(turned(Path()..addRect(stampArea)), tealLight, 1.2)
    ..fill(turned(lines([24, -2, 33, -16, 43, -2], close: true)), mustard, 1)
    ..fill(turned(oval(39.6, -19, 5, 5)), brick, .8);
  final marks = Path()
    ..addPath(oval(16, -14, 23, 23), Offset.zero)
    ..addPath(oval(16, -14, 16, 16), Offset.zero);
  for (final y in [-20.0, -14.0, -8.0]) {
    marks.addPath(curve(-14, y, -4, y - 4, 5, y), Offset.zero);
  }
  ink.thin(turned(marks), 1);
  // It was written with this.
  Path held(Path path) => moved(path, const Offset(16, 40), angle: -.42);
  ink
    ..fill(held(box(16, 0, 56, 9, 4)), brickShade, 1.6)
    ..fill(held(box(-14, 0, 9, 8, 1.4)), mustard, 1.3)
    ..fill(held(lines([-18, -3.6, -36, 0, -18, 3.6], close: true)), _steel, 1.4)
    ..thin(held(lines([-35, 0, -24, 0])), .9)
    ..thin(held(lines([8, -4.4, 8, 4.4])), 1.2)
    ..thin(held(lines([20, -7, 42, -7])), 2)
    ..thin(curve(-46, 53, -36, 47, -28, 53), 1.6)
    ..thin(curve(-28, 53, -24, 56, -20, 53), 1.6);
}

/// Clay jars that keep water cool in a window of turned wood.
void drawWaterJars(PressInk ink) {
  final window = Path()
    ..moveTo(-47, 42)
    ..lineTo(-47, -20)
    ..cubicTo(-47, -46, -18, -50, 0, -66)
    ..cubicTo(18, -50, 47, -46, 47, -20)
    ..lineTo(47, 42)
    ..close();
  final net = Path();
  for (var i = -14; i < 15; i++) {
    net
      ..moveTo(i * 9.4 - 62, -64)
      ..relativeLineTo(110, 110)
      ..moveTo(i * 9.4 + 62, -64)
      ..relativeLineTo(-110, 110);
  }
  ink.fill(window, straw, 1.8);
  ink.canvas
    ..save()
    ..clipPath(window);
  ink.canvas.drawPath(net, pen(ink.tone(walnut).withValues(alpha: .62), 1.8));
  ink.canvas.restore();
  ink.thin(window, 1.8);
  final jar = Path()
    ..moveTo(-9, -44)
    ..lineTo(9, -44)
    ..quadraticBezierTo(6, -32, 7, -22)
    ..cubicTo(27, -14, 30, 14, 13, 31)
    ..lineTo(-13, 31)
    ..cubicTo(-30, 14, -27, -14, -7, -22)
    ..quadraticBezierTo(-6, -32, -9, -44)
    ..close();
  for (final (x, y, size) in const [(-21.0, 14.0, .92), (22.0, 10.0, 1.05)]) {
    Path put(Path path) => moved(path, Offset(x, y), scale: size);
    ink
      ..fill(put(jar), clay, 1.6)
      ..tint(
        put(
          Path()
            ..moveTo(3, -22)
            ..cubicTo(17, -12, 18, 12, 6, 31)
            ..lineTo(13, 31)
            ..cubicTo(30, 14, 27, -14, 7, -22)
            ..close(),
        ),
        clayShade,
      )
      ..thin(put(curve(-20, -4, 0, 4, 21, -4)), 1.2)
      ..thin(put(lines([-18, 3, -12, 8, -6, 3, 0, 8, 6, 3, 12, 8, 18, 3])), 1.2)
      ..fill(put(box(0, -45, 22, 5, 2)), brass, 1.3)
      ..fill(put(oval(0, -50, 6, 6)), brass, 1.2);
  }
  ink
    ..fill(oval(0, 45, 100, 14), brass, 1.7)
    ..thin(oval(0, 44, 84, 8), 1);
}

void drawFan(PressInk ink) {
  const middle = Offset(0, -16);
  final blade = Path()
    ..moveTo(0, 0)
    ..cubicTo(-14, -8, -18, -30, -2, -32)
    ..cubicTo(12, -32, 10, -14, 0, 0)
    ..close();
  final wires = Path();
  for (var i = 0; i < 20; i++) {
    final from = middle + Offset.fromDirection(i * pi / 10, 9);
    final to = middle + Offset.fromDirection(i * pi / 10 + .24, 39);
    wires
      ..moveTo(from.dx, from.dy)
      ..lineTo(to.dx, to.dy);
  }
  ink
    ..fill(box(0, 31, 11, 22, 2), tealShade)
    ..fill(
      Path()
        ..moveTo(-31, 58)
        ..quadraticBezierTo(-29, 42, -10, 40)
        ..lineTo(10, 40)
        ..quadraticBezierTo(29, 42, 31, 58)
        ..close(),
      teal,
      1.7,
    )
    ..fill(both(oval(11, 51, 6, 6)), mustard, 1.1)
    ..fill(oval(0, 50, 8, 8), brick, 1.2)
    ..tint(oval(middle.dx, middle.dy, 78, 78), cream);
  for (var i = 0; i < 4; i++) {
    ink.fill(moved(blade, middle, angle: i * pi / 2 + .5), brass, 1.4);
  }
  ink
    ..thin(wires, .9)
    ..thin(oval(middle.dx, middle.dy, 78, 78), 2.6)
    ..thin(oval(middle.dx, middle.dy, 58, 58), .9)
    ..thin(oval(middle.dx, middle.dy, 38, 38), .9)
    ..fill(oval(middle.dx, middle.dy, 17, 17), brick, 1.6)
    ..fill(tentStar(4.6).shift(middle), cream, .8);
}
