import 'dart:math';

import 'package:flutter/painting.dart';

import 'package:dayleaf/features/leaf/art/washi.dart';
import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/oldtime/shapes.dart';
import 'package:dayleaf/shared/language.dart';

const oldtimeTapes = [
  tentmaker,
  news,
  ticket,
  Washi('film', Color(0xFF2B2420), _film),
  Washi('tiles', Color(0xFFF4EBD3), _tiles),
  Washi('kilim', Color(0xFFA9311F), _kilim),
  airmail,
  Washi('lattice', Color(0xFFD9A860), _lattice),
];

const tentmaker = Washi('tentmaker', Color(0xFFF8ECCB), _tentmaker);
const news = Washi('news', Color(0xFFEFE8D6), _news);
const ticket = Washi('ticket', Color(0xFFF2C4A8), _ticket);
const airmail = Washi('airmail', Color(0xFFFBF4E2), _airmail);

const _print = TextStyle(fontFamily: 'Rakkas', height: 1, color: coffee);

/// The patchwork of the tentmakers in Cairo.
void _tentmaker(Canvas canvas, double from, double to) {
  final red = Path(), blue = Path(), gold = Path(), white = Path();
  final redTop = Path(), blueTop = Path();
  for (final y in [-12.05, 12.05]) {
    blue.addRect(Rect.fromLTRB(from, y - 1.45, to, y + 1.45));
  }
  var isEven = true;
  for (var x = from + 11; x < to + 14; x += 23) {
    final at = Offset(x, 0), next = Offset(x + 11.5, 0);
    (isEven ? red : blue).addPath(tentStar(10), at);
    white.addPath(tentStar(5.4), at);
    (isEven ? blueTop : redTop).addOval(Rect.fromCircle(center: at, radius: 2));
    gold.addPath(sided(4, 4.6), next);
    redTop
      ..addPath(sided(4, 2), next)
      ..addPath(sided(3, 3.2), next - const Offset(0, 8))
      ..addPath(sided(3, 3.2, from: pi / 2), next + const Offset(0, 8));
    isEven = !isEven;
  }
  const crimson = Color(0xFFC02F22);
  canvas
    ..drawPath(red, fill(crimson))
    ..drawPath(blue, fill(indigo))
    ..drawPath(gold, fill(mustard))
    ..drawPath(white, fill(const Color(0xFFF8ECCB)))
    ..drawPath(redTop, fill(crimson))
    ..drawPath(blueTop, fill(indigo));
}

void _news(Canvas canvas, double from, double to) {
  final random = Random(3);
  final text = Path(), rules = Path();
  const heads = ['نتيجة زمان', 'أهلًا بالجمعة', 'الجو جميل'];
  var i = 0;
  for (var x = from + 6; x < to; x += 66) {
    final head = leafText(
      heads[i++ % heads.length],
      _print.copyWith(fontSize: 11.5),
      language: Language.arabic,
    );
    head.paint(canvas, Offset(x + 56 - head.width, -10.4));
    for (var y = 5.0; y < 13; y += 2.9) {
      text
        ..moveTo(x + random.nextDouble() * 6, y)
        ..lineTo(x + 26, y)
        ..moveTo(x + 30 + random.nextDouble() * 5, y)
        ..lineTo(x + 56, y);
    }
    rules
      ..moveTo(x + 61, -11)
      ..lineTo(x + 61, 11);
  }
  canvas
    ..drawPath(text, pen(coffee.withValues(alpha: .54), 1.1))
    ..drawPath(rules, pen(coffee, .8));
}

/// Torn from the roll of a conductor.
void _ticket(Canvas canvas, double from, double to) {
  const ink = Color(0xFFA3341F);
  final frames = Path(), inner = Path(), holes = Path();
  for (var x = from + 5; x < to; x += 62) {
    frames.addRect(Rect.fromLTWH(x, -10, 52, 20));
    inner.addRect(Rect.fromLTWH(x + 2.2, -7.8, 47.6, 15.6));
    final price = leafText(
      '٢١',
      _print.copyWith(fontSize: 17, color: ink),
      language: Language.arabic,
    );
    price.paint(canvas, Offset(x + 6, -7.6));
    final name = leafText(
      'تذكرة',
      _print.copyWith(fontSize: 11.5, color: ink),
      language: Language.arabic,
    );
    name.paint(canvas, Offset(x + 46 - name.width, -4.8));
    for (var y = -11.0; y < 13; y += 4.4) {
      holes.addOval(Rect.fromCircle(center: Offset(x + 57, y), radius: 1.15));
    }
  }
  canvas
    ..drawPath(frames, pen(ink, 1))
    ..drawPath(inner, pen(ink, .5))
    ..drawPath(holes, fill(ink.withValues(alpha: .6)));
}

/// Three pictures of a sunset on the Nile, over and over.
void _film(Canvas canvas, double from, double to) {
  final holes = Path(), skies = Path(), suns = Path(), water = Path();
  final sails = Path();
  for (var x = from + 2; x < to; x += 6.6) {
    for (final y in [-10.4, 10.4]) {
      holes.addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x + 1.6, y), width: 3.4, height: 3.2),
          const Radius.circular(.8),
        ),
      );
    }
  }
  var i = 0;
  for (var x = from + 2; x < to; x += 30) {
    final picture = Rect.fromLTRB(x, -7, x + 26, 7);
    skies.addRRect(RRect.fromRectAndRadius(picture, const Radius.circular(1)));
    suns.addArc(
      Rect.fromCircle(center: Offset(x + 18, 3), radius: 4.4),
      pi,
      pi,
    );
    water.addRect(Rect.fromLTRB(x, 3, x + 26, 7));
    final boat = x + 7 + (i % 3) * 3;
    sails
      ..addPath(
        lines([boat, -5, boat + 5.6, 2.4, boat - 3, 2.4], close: true),
        Offset.zero,
      )
      ..addPath(
        lines([
          boat - 5,
          3,
          boat + 6,
          3,
          boat + 3,
          5.4,
          boat - 3,
          5.4,
        ], close: true),
        Offset.zero,
      );
    i++;
  }
  canvas
    ..drawPath(holes, fill(const Color(0xFFF1E5CB)))
    ..drawPath(skies, fill(const Color(0xFFF0B968)))
    ..drawPath(suns, fill(const Color(0xFFD9502F)))
    ..drawPath(water, fill(const Color(0xFF3E7F78)))
    ..drawPath(sails, fill(const Color(0xFFFBF0D8)));
}

/// The floor of an old flat.
void _tiles(Canvas canvas, double from, double to) {
  const side = 13.5;
  final petals = Path(), corners = Path(), dots = Path(), joints = Path();
  final leaf = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(3.6, -2.4, 5.6, -5.6)
    ..quadraticBezierTo(2.4, -3.6, 0, 0)
    ..close();
  for (var x = from; x < to + side; x += side) {
    for (final y in [-side, 0.0]) {
      final at = Offset(x + side / 2, y + side / 2);
      for (var i = 0; i < 4; i++) {
        petals.addPath(
          moved(leaf, Offset.zero, angle: i * pi / 2, scale: 1.02),
          at,
        );
        final corner = at + Offset.fromDirection(pi / 4 + i * pi / 2, 9.54);
        corners.addPath(sided(4, 3.4), corner);
      }
      dots.addOval(Rect.fromCircle(center: at, radius: 1.5));
    }
    joints
      ..moveTo(x, -side)
      ..lineTo(x, side);
  }
  joints
    ..moveTo(from, 0)
    ..lineTo(to, 0);
  canvas
    ..drawPath(petals, pen(teal, 2.2))
    ..drawPath(petals, fill(teal))
    ..drawPath(corners, fill(brick))
    ..drawPath(dots, fill(mustard))
    ..drawPath(joints, pen(const Color(0x522E231A), .6));
}

void _kilim(Canvas canvas, double from, double to) {
  final cream = Path(), dark = Path(), gold = Path(), blue = Path();
  Path steps(double size) => union([
    for (final (w, h) in const [(1.0, .22), (.72, .5), (.42, .78), (.16, 1.0)])
      box(0, 0, 20 * size * w, 20 * size * h, 0),
  ]);
  final large = steps(1), middle = steps(.66), small = steps(.3);
  for (final y in [-12.2, 12.2]) {
    dark.addRect(Rect.fromLTRB(from, y - 1.3, to, y + 1.3));
  }
  for (var x = from + 6; x < to + 16; x += 26) {
    final at = Offset(x, 0);
    cream.addPath(large, at);
    blue.addPath(middle, at);
    gold.addPath(small, at);
    for (final y in [-7.4, 7.4]) {
      gold.addPath(sided(4, 3), at + Offset(13, y));
    }
    dark.addPath(sided(4, 2.6), at + const Offset(13, 0));
  }
  final threads = Path();
  for (var x = from; x < to; x += 1.9) {
    threads
      ..moveTo(x, -14)
      ..lineTo(x, 14);
  }
  canvas
    ..drawPath(cream, fill(const Color(0xFFF6E6C2)))
    ..drawPath(blue, fill(const Color(0xFF23566B)))
    ..drawPath(gold, fill(mustard))
    ..drawPath(dark, fill(const Color(0xFF3A1A12)))
    ..drawPath(threads, pen(const Color(0x1F1A0A04), .6));
}

void _airmail(Canvas canvas, double from, double to) {
  final red = Path(), blue = Path();
  var isRed = true;
  for (var x = from - 8; x < to + 8; x += 11) {
    for (final (top, bottom) in const [(-13.5, -8.6), (8.6, 13.5)]) {
      (isRed ? red : blue).addPath(
        lines([
          x + 4, top, x + 10.4, top, x + 6.4, bottom, x, bottom, //
        ], close: true),
        Offset.zero,
      );
    }
    isRed = !isRed;
  }
  canvas
    ..drawPath(red, fill(brick))
    ..drawPath(blue, fill(const Color(0xFF2D5A8E)));
  for (var x = from + 12; x < to; x += 92) {
    final words = leafText(
      'PAR AVION',
      const TextStyle(
        fontFamily: 'Changa',
        fontSize: 9.4,
        height: 1,
        letterSpacing: 1,
        color: Color(0xFF2D5A8E),
        fontVariations: [FontVariation.weight(700)],
      ),
    );
    words.paint(canvas, Offset(x, -3.4));
    canvas.drawPath(
      moved(_smallPlane, Offset(x + words.width + 12, .4)),
      fill(const Color(0xFF2D5A8E)),
    );
  }
}

final _smallPlane = lines([
  -6, -.9, -1, -1, -3.4, -6, -1.6, -6, 2.8, -1, 6, -.7, 7, 0, 6, .7, //
  2.8, 1, -1.6, 6, -3.4, 6, -1, 1, -6, .9, -7.4, 2.6, -8.4, 2.6, -7.6, 0,
  -8.4, -2.6, -7.4, -2.6,
], close: true);

/// Turned wood in front of a window.
void _lattice(Canvas canvas, double from, double to) {
  final bars = Path(), knots = Path(), light = Path();
  const step = 9.0;
  for (var x = from; x < to + step; x += step) {
    bars
      ..moveTo(x, -14)
      ..lineTo(x, 14);
    for (final y in [-9.0, 0.0, 9.0]) {
      knots.addOval(Rect.fromCircle(center: Offset(x, y), radius: 3));
      light.addOval(
        Rect.fromCircle(center: Offset(x - .8, y - .9), radius: .9),
      );
      bars.addPath(sided(4, 1.9), Offset(x + step / 2, y));
      bars.addPath(sided(4, 1.9), Offset(x, y + step / 2));
    }
  }
  for (final y in [-9.0, 0.0, 9.0]) {
    bars
      ..moveTo(from, y)
      ..lineTo(to, y);
  }
  canvas
    ..drawRect(Rect.fromLTRB(from, -14, to, 14), fill(const Color(0xFFF2D08B)))
    ..drawPath(bars, pen(const Color(0xFF6B3D1C), 2))
    ..drawPath(knots, fill(const Color(0xFF7E4A24)))
    ..drawPath(light, fill(const Color(0xFFC98E57)));
}
