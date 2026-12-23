import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/intro/logic/intro_layout.dart';

enum _Kind { tulip, daisy, poppy, mushroom, fern, grass }

const _red = Color(0xFFEF6F53);
const _pink = Color(0xFFF7A8B4);
const _yellow = Color(0xFFFBD05C);
const _cream = Color(0xFFFFF6E2);
const _lilac = Color(0xFFC3A9E6);
const _stem = Color(0xFF3F7D55);
const _blade = Color(0xFF4F9463);
const _ink = Color(0xFF2A3A32);

typedef _Plant = ({
  _Kind kind,
  double x,
  double size,
  Color color,
  bool behind,
});

/// By their place across the ground, from 0 to 1.
const List<_Plant> _plants = [
  (kind: _Kind.fern, x: .03, size: 1.5, color: _blade, behind: true),
  (kind: _Kind.tulip, x: .1, size: 1.35, color: _red, behind: true),
  (kind: _Kind.tulip, x: .19, size: 1.05, color: _pink, behind: true),
  (kind: _Kind.fern, x: .85, size: 1.25, color: _blade, behind: true),
  (kind: _Kind.poppy, x: .91, size: 1.45, color: _yellow, behind: true),
  (kind: _Kind.tulip, x: .98, size: 1.1, color: _lilac, behind: true),
  (kind: _Kind.grass, x: .01, size: 1.1, color: _stem, behind: false),
  (kind: _Kind.daisy, x: .06, size: .95, color: _cream, behind: false),
  (kind: _Kind.grass, x: .14, size: .9, color: _blade, behind: false),
  (kind: _Kind.mushroom, x: .2, size: .95, color: _red, behind: false),
  (kind: _Kind.grass, x: .28, size: .8, color: _stem, behind: false),
  (kind: _Kind.grass, x: .71, size: .85, color: _blade, behind: false),
  (kind: _Kind.daisy, x: .79, size: 1.05, color: _cream, behind: false),
  (kind: _Kind.poppy, x: .87, size: .82, color: _pink, behind: false),
  (kind: _Kind.grass, x: .95, size: 1.05, color: _stem, behind: false),
];

void paintPlants(
  Canvas canvas,
  IntroLayout layout, {
  required bool behindPad,
  required double seconds,
  required double gust,
  required Color light,
}) {
  // Next to the pad on a wide screen, or across all of a narrow one.
  final width = layout.isWide ? layout.size.width * .5 : layout.size.width;
  for (final plant in _plants) {
    if (plant.behind != behindPad) continue;
    final x = plant.x * width;
    final sway =
        .045 * sin(seconds * 1.3 + plant.x * 9) +
        gust * (.2 + .06 * sin(seconds * 17 + plant.x * 20));
    canvas
      ..save()
      ..translate(x, layout.crest(x) + 5 * layout.unit)
      ..scale(plant.size * layout.unit);
    _draw(canvas, plant, sway, light);
    canvas.restore();
  }
}

/// Each about 60 high, growing up from the origin.
void _draw(Canvas canvas, _Plant plant, double sway, Color light) {
  Color lit(Color color) => Color.from(
    alpha: 1,
    red: color.r * light.r,
    green: color.g * light.g,
    blue: color.b * light.b,
  );
  Paint fill(Color color) => Paint()..color = lit(color);
  Paint pen(Color color, double width) => Paint()
    ..color = lit(color)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;

  /// A stem that bends with the wind. Goes on at its tip.
  void stem(double height, {bool leaves = true}) {
    final tip = Offset(sin(sway) * height, -cos(sway) * height);
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(0, -height * .55, tip.dx, tip.dy),
      pen(_stem, 3.6),
    );
    if (leaves) {
      for (final side in [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(0, -4)
            ..quadraticBezierTo(side * 17, -12, side * 15, -height * .52)
            ..quadraticBezierTo(side * 3, -height * .3, 0, -4),
          fill(_blade),
        );
      }
    }
    canvas
      ..translate(tip.dx, tip.dy)
      ..rotate(sway * 1.6);
  }

  switch (plant.kind) {
    case _Kind.tulip:
      stem(56);
      canvas
        ..drawPath(
          Path()
            ..moveTo(-13, -21)
            ..quadraticBezierTo(-8, -17, -6, -13)
            ..quadraticBezierTo(-3, -23, 0, -26)
            ..quadraticBezierTo(3, -23, 6, -13)
            ..quadraticBezierTo(8, -17, 13, -21)
            ..cubicTo(17, -4, 10, 5, 0, 5)
            ..cubicTo(-10, 5, -17, -4, -13, -21),
          fill(plant.color),
        )
        ..drawPath(
          Path()
            ..moveTo(0, -26)
            ..cubicTo(9, -14, 8, -2, 0, 5)
            ..cubicTo(-8, -2, -9, -14, 0, -26),
          fill(Color.lerp(plant.color, _cream, .28)!),
        );
    case _Kind.daisy:
      stem(44);
      for (var i = 0; i < 9; i++) {
        canvas
          ..save()
          ..rotate(i * 2 * pi / 9)
          ..drawOval(
            Rect.fromCenter(center: const Offset(0, -11), width: 9, height: 16),
            fill(plant.color),
          )
          ..restore();
      }
      canvas.drawCircle(Offset.zero, 7, fill(_yellow));
      _face(canvas, fill(_ink), pen(_ink, 1.2), .72);
    case _Kind.poppy:
      stem(52, leaves: false);
      for (final (x, y) in const [(-8.0, -4.0), (8.0, -4.0), (0.0, -10.0)]) {
        canvas.drawCircle(Offset(x, y), 10.5, fill(plant.color));
      }
      canvas
        ..drawCircle(
          const Offset(0, 1),
          9.5,
          fill(Color.lerp(plant.color, _red, .22)!),
        )
        ..drawCircle(const Offset(0, -4), 4.4, fill(_ink));
    case _Kind.mushroom:
      canvas
        ..drawRRect(
          RRect.fromLTRBR(-8.5, -26, 8.5, 2, const Radius.circular(7)),
          fill(_cream),
        )
        ..drawPath(
          Path()
            ..moveTo(-24, -24)
            ..cubicTo(-23, -52, 23, -52, 24, -24)
            ..quadraticBezierTo(0, -17, -24, -24),
          fill(plant.color),
        );
      for (final (x, y, r) in const [
        (-11.0, -33.0, 3.8),
        (4.0, -39.0, 4.6),
        (14.0, -29.0, 3.2),
      ]) {
        canvas.drawCircle(Offset(x, y), r, fill(_cream));
      }
      canvas.translate(0, -14);
      _face(canvas, fill(_ink), pen(_ink, 1.3), .9);
    case _Kind.fern:
      for (var i = -2; i <= 2; i++) {
        final angle = i * .42 + sway * 1.3;
        canvas
          ..save()
          ..rotate(angle)
          ..drawPath(
            Path()
              ..moveTo(0, 2)
              ..quadraticBezierTo(-11, -30, 0, -58.0 + i.abs() * 9)
              ..quadraticBezierTo(11, -30, 0, 2),
            fill(i.isEven ? _blade : _stem),
          )
          ..restore();
      }
    case _Kind.grass:
      for (var i = 0; i < 6; i++) {
        final x = i * 5.0 - 13;
        final height = 20.0 + (i * 13) % 17;
        final lean = (i - 2.5) * 2.4 + sway * 60;
        canvas.drawPath(
          Path()
            ..moveTo(x - 3, 4)
            ..quadraticBezierTo(x, -height * .5, x + lean, -height)
            ..quadraticBezierTo(x + 3, -height * .4, x + 3.4, 4),
          fill(i.isEven ? plant.color : _blade),
        );
      }
  }
}

void _face(Canvas canvas, Paint dot, Paint line, double size) {
  canvas
    ..drawCircle(Offset(-2.8 * size, -.6), 1.1 * size, dot)
    ..drawCircle(Offset(2.8 * size, -.6), 1.1 * size, dot)
    ..drawPath(
      Path()
        ..moveTo(-1.4 * size, 1.4 * size)
        ..quadraticBezierTo(0, 3 * size, 1.4 * size, 1.4 * size),
      line,
    );
}
