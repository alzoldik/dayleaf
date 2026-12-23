import 'dart:math';

import 'package:flutter/painting.dart';

import 'package:dayleaf/features/leaf/art/washi.dart';
import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/workshop/shapes.dart';

const workshopTapes = [
  hazard,
  Washi('camo', Color(0xFF6E7655), _camo),
  Washi('carbon', Color(0xFF394046), _carbon),
  ruler,
  Washi('plate', Color(0xFF9AA5AA), _plate),
  Washi('denim', denim, _denim),
  strap,
  Washi('race', Color(0xFFF4F2EA), _race),
];

const hazard = Washi('hazard', Color(0xFFF5B51E), _hazard);
const ruler = Washi('ruler', Color(0xFFF6CE4B), _ruler);
const strap = Washi('strap', Color(0xFF8A5229), _strap);

void _hazard(Canvas canvas, double from, double to) {
  final bars = Path();
  for (var x = from - 26; x < to + 26; x += 24) {
    bars.addPath(
      lines([x, 14, x + 12, 14, x + 34, -14, x + 22, -14], close: true),
      Offset.zero,
    );
  }
  canvas.drawPath(bars, fill(const Color(0xFF1E2327)));
  // Rubbed off here and there.
  final random = Random(5);
  final worn = Path();
  for (var i = 0; i < (to - from) / 3; i++) {
    worn.addOval(
      Rect.fromCircle(
        center: Offset(
          from + random.nextDouble() * (to - from),
          random.nextDouble() * 26 - 13,
        ),
        radius: random.nextDouble() * .7,
      ),
    );
  }
  canvas.drawPath(worn, fill(const Color(0x66F7E3B0)));
}

void _camo(Canvas canvas, double from, double to) {
  final random = Random(12);
  for (final (color, size) in const [
    (Color(0xFF9A9A6E), 9.0),
    (Color(0xFF434B36), 8.0),
    (Color(0xFF262B22), 5.4),
  ]) {
    for (var x = from; x < to + 8; x += 15) {
      final at = Offset(
        x + random.nextDouble() * 9,
        random.nextDouble() * 24 - 12,
      );
      canvas.drawPath(
        moved(blob(random, size), at, angle: random.nextDouble() * 3),
        fill(color),
      );
    }
  }
}

void _carbon(Canvas canvas, double from, double to) {
  const step = 6.0;
  final light = Path(), dark = Path(), across = Path(), down = Path();
  var column = 0;
  for (var x = from; x < to; x += step) {
    for (var row = -3; row < 3; row++) {
      final isLight = (column + row).isEven;
      final y = row * step;
      (isLight ? light : dark).addRect(
        Rect.fromLTWH(x + .5, y + .5, step - 1, step - 1),
      );
      for (final i in [2.0, 4.0]) {
        isLight
            ? across.addPath(lines([x + 1, y + i, x + 5, y + i]), Offset.zero)
            : down.addPath(lines([x + i, y + 1, x + i, y + 5]), Offset.zero);
      }
    }
    column++;
  }
  canvas
    ..drawPath(light, fill(const Color(0xFF566069)))
    ..drawPath(dark, fill(const Color(0xFF232A2F)))
    ..drawPath(across, pen(const Color(0x33FFFFFF), .7))
    ..drawPath(down, pen(const Color(0x40000000), .7))
    ..drawLine(Offset(from, 0), Offset(to, 0), pen(orange, 2.4));
}

/// Marked every 4 units, with a number at every tenth mark.
void _ruler(Canvas canvas, double from, double to) {
  final marks = Path();
  var i = 0;
  for (var x = from + 4; x < to; x += 4) {
    final long = i % 10 == 0 ? 13.0 : (i % 5 == 0 ? 9.0 : 5.4);
    marks
      ..moveTo(x, -14)
      ..lineTo(x, -14 + long);
    if (i % 10 == 0) {
      final number = leafText(
        '${i ~/ 10 + 1}',
        const TextStyle(
          fontFamily: 'Changa',
          fontSize: 13,
          height: 1,
          color: coal,
          fontVariations: [FontVariation.weight(800)],
        ),
      );
      number.paint(canvas, Offset(x + 3.4, -1.4));
    }
    i++;
  }
  canvas
    ..drawPath(marks, pen(coal, 1.1))
    ..drawLine(Offset(from, 12), Offset(to, 12), pen(orange, 2));
}

void _plate(Canvas canvas, double from, double to) {
  final raised = studs(Rect.fromLTRB(from + 3, -9, to, 9), 9, size: .56);
  canvas
    ..drawPath(
      raised.shift(const Offset(.7, .9)),
      fill(const Color(0x8C39444A)),
    )
    ..drawPath(raised, fill(const Color(0xFFD9E0E2)));
}

void _denim(Canvas canvas, double from, double to) {
  final weave = Path();
  for (var x = from - 28; x < to; x += 2.6) {
    weave
      ..moveTo(x, 14)
      ..lineTo(x + 28, -14);
  }
  final seam = Path();
  for (var x = from + 4; x < to; x += 7) {
    for (final y in [-10.0, -6.8, 10.0]) {
      seam
        ..moveTo(x, y)
        ..lineTo(x + 4, y);
    }
  }
  canvas
    ..drawPath(weave, pen(const Color(0x336F9BBE), .9))
    ..drawPath(seam, pen(const Color(0xFFE9A24A), 1.4));
  for (var x = from + 40; x < to; x += 78) {
    canvas
      ..drawCircle(Offset(x, 2), 4.4, fill(const Color(0xFF9A5A24)))
      ..drawCircle(Offset(x - .4, 1.5), 3.4, fill(const Color(0xFFE0A05A)))
      ..drawCircle(Offset(x, 2), 1.4, fill(const Color(0xFF7A4418)));
  }
}

/// A belt with its holes.
void _strap(Canvas canvas, double from, double to) {
  final random = Random(4);
  final grain = Path();
  for (var x = from; x < to; x += 1.6) {
    grain.addOval(
      Rect.fromCenter(
        center: Offset(x, random.nextDouble() * 26 - 13),
        width: 1 + random.nextDouble() * 2,
        height: 1,
      ),
    );
  }
  final seams = Path(), holes = Path();
  for (var x = from + 3; x < to; x += 7) {
    for (final y in [-10.0, 10.0]) {
      seams
        ..moveTo(x, y)
        ..lineTo(x + 4, y);
    }
  }
  for (var x = from + 16; x < to; x += 22) {
    holes.addOval(Rect.fromCircle(center: Offset(x, 0), radius: 2.7));
  }
  canvas
    ..drawPath(grain, fill(const Color(0x40331A08)))
    ..drawPath(seams, pen(const Color(0xFFE9B676), 1.3))
    ..drawPath(holes, pen(const Color(0xFFD9A441), 2.6))
    ..drawPath(holes, fill(const Color(0xFF2A1508)));
}

void _race(Canvas canvas, double from, double to) {
  const step = 6.8;
  final black = Path();
  var column = 0;
  for (var x = from; x < to; x += step) {
    for (var row = -2; row < 2; row++) {
      if ((column + row).isOdd) continue;
      black.addRect(Rect.fromLTWH(x, row * step, step, step));
    }
    column++;
  }
  canvas.drawPath(black, fill(coal));
}
