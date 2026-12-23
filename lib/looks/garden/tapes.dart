import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/leaf/art/washi.dart';

const gardenTapes = [
  gingham,
  Washi('confetti', Color(0xFFF3E6C8), _confetti),
  Washi('fern', Color(0xFFBFD3B4), _fern),
  Washi('waves', Color(0xFFBCD6E6), _waves),
  citrus,
  Washi('stripes', Color(0xFFE9764F), _stripes),
  dots,
  Washi('kraft', Color(0xFFD2AE82), _kraft),
];

const gingham = Washi('gingham', Color(0xFFF7DCD3), _gingham);
const citrus = Washi('citrus', Color(0xFFF6CC66), _citrus);
const dots = Washi('dots', Color(0xFF3B6B57), _dots);

Paint _paint(int color) => Paint()..color = Color(color);

Paint _pen(int color, double width) => Paint()
  ..color = Color(color)
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;

void _gingham(Canvas canvas, double from, double to) {
  final paint = _paint(0x66D9482B);
  for (var x = from; x < to; x += 9) {
    canvas.drawRect(Rect.fromLTWH(x, -14, 4.5, 28), paint);
  }
  for (var y = -13.5; y < 14; y += 9) {
    canvas.drawRect(Rect.fromLTRB(from, y, to, y + 4.5), paint);
  }
}

void _confetti(Canvas canvas, double from, double to) {
  const colors = [0xFFE2563A, 0xFF4F86B8, 0xFF5C8A4E, 0xFFE07A8B];
  final random = Random(4);
  for (var x = from; x < to; x += 5) {
    canvas
      ..save()
      ..translate(x, random.nextDouble() * 24 - 12)
      ..rotate(random.nextDouble() * pi)
      ..drawRect(
        const Rect.fromLTWH(-2.4, -1, 4.8, 2),
        _paint(colors[random.nextInt(colors.length)]),
      )
      ..restore();
  }
}

void _fern(Canvas canvas, double from, double to) {
  final stem = _pen(0xFF4B7B53, 1.4);
  final blade = _paint(0xFF5C8A4E);
  canvas.drawLine(Offset(from, 0), Offset(to, 0), stem);
  for (var x = from; x < to; x += 9) {
    for (final side in [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, 0)
          ..quadraticBezierTo(x + 1, side * 9, x + 9, side * 10)
          ..quadraticBezierTo(x + 9, side * 2, x, 0),
        blade,
      );
    }
  }
}

void _waves(Canvas canvas, double from, double to) {
  final pen = _pen(0xFF4F86B8, 1.6);
  for (var row = 0; row < 4; row++) {
    final y = -10.0 + row * 7;
    final path = Path()..moveTo(from - (row.isEven ? 0 : 6), y);
    for (var x = from; x < to + 12; x += 12) {
      path.relativeQuadraticBezierTo(6, -7, 12, 0);
    }
    canvas.drawPath(path, pen);
  }
}

void _citrus(Canvas canvas, double from, double to) {
  final skin = _paint(0xFFEC8A32);
  final flesh = _paint(0xFFFBD98A);
  final line = _pen(0xFFEC8A32, 1.2);
  var up = false;
  for (var x = from + 8; x < to + 14; x += 21) {
    final center = Offset(x, up ? -9 : 8);
    canvas
      ..drawCircle(center, 11, skin)
      ..drawCircle(center, 8.6, flesh);
    for (var i = 0; i < 6; i++) {
      canvas.drawLine(
        center,
        center + Offset.fromDirection(i * pi / 3, 8.6),
        line,
      );
    }
    up = !up;
  }
}

void _stripes(Canvas canvas, double from, double to) {
  final pen = _pen(0xFFFBE9D8, 3.4);
  for (var x = from - 28; x < to; x += 11) {
    canvas.drawLine(Offset(x, 16), Offset(x + 28, -16), pen);
  }
}

void _dots(Canvas canvas, double from, double to) {
  final paint = _paint(0xFFF6F0DC);
  var row = 0;
  for (var x = from + 4; x < to; x += 7) {
    for (var y = row.isEven ? -9.0 : -4.5; y < 13; y += 9) {
      canvas.drawCircle(Offset(x, y), 1.7, paint);
    }
    row++;
  }
}

void _kraft(Canvas canvas, double from, double to) {
  final random = Random(9);
  for (var x = from; x < to; x += 2.5) {
    final y = random.nextDouble() * 26 - 13;
    canvas.drawLine(
      Offset(x, y),
      Offset(x + 3 + random.nextDouble() * 5, y + random.nextDouble() * 2 - 1),
      _pen(random.nextBool() ? 0x33805630 : 0x55F2DDBE, .8),
    );
  }
}
