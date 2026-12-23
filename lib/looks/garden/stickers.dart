import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/looks/art/shapes.dart';

const gardenStickers = [
  Sticker('leaf', _leaf),
  Sticker('sun', _sun),
  Sticker('coffee', _coffee),
  Sticker('heart', _heart),
  Sticker('strawberry', _strawberry),
  Sticker('plane', _plane),
  Sticker('cake', _cake),
  Sticker('flower', _flower),
  Sticker('camera', _camera),
  Sticker('cloud', _cloud),
  Sticker('gift', _gift),
  Sticker('star', _star),
];

const _ink = Color(0xFF24332C);
const _red = Color(0xFFE2563A);
const _pink = Color(0xFFF2A0AC);
const _yellow = Color(0xFFF6C644);
const _green = Color(0xFF6FA35F);
const _deep = Color(0xFF3B7258);
const _blue = Color(0xFF7DB4DB);
const _cream = Color(0xFFFFF3DC);
const _brown = Color(0xFFA06A45);

void _leaf(StickerInk ink) {
  final blade = Path()
    ..moveTo(-24, 22)
    ..cubicTo(-34, -14, -6, -34, 30, -30)
    ..cubicTo(34, 4, 12, 32, -24, 22);
  ink
    ..line(curve(-32, 32, -28, 24, -22, 20), _deep, 4)
    ..fill(blade, _green)
    ..line(curve(-22, 20, -2, -4, 22, -22), _deep, 2.6)
    ..line(curve(-10, 7, -14, -4, -12, -12), _deep, 2)
    ..line(curve(2, -5, -2, -14, 0, -20), _deep, 2)
    ..line(curve(-6, 4, 6, 10, 14, 8), _deep, 2)
    ..line(curve(8, -10, 16, -4, 24, -6), _deep, 2);
}

void _sun(StickerInk ink) {
  for (var i = 0; i < 10; i++) {
    final way = Offset.fromDirection(i * pi / 5);
    ink.line(
      Path()
        ..moveTo(way.dx * 25, way.dy * 25)
        ..lineTo(way.dx * 34, way.dy * 34),
      _yellow,
      5,
    );
  }
  ink
    ..fill(oval(0, 0, 40, 40), _yellow)
    ..fill(oval(-10, 5, 7, 4), _pink)
    ..fill(oval(10, 5, 7, 4), _pink)
    ..line(curve(-9, -3, -6, -6, -3, -3), _ink, 2)
    ..line(curve(3, -3, 6, -6, 9, -3), _ink, 2)
    ..line(curve(-4, 5, 0, 9, 4, 5), _ink, 2);
}

void _coffee(StickerInk ink) {
  ink
    ..line(curve(-7, -22, -12, -28, -6, -34), _brown, 2.6)
    ..line(curve(5, -22, 0, -28, 6, -34), _brown, 2.6)
    ..line(
      Path()..addOval(Rect.fromCircle(center: const Offset(20, 2), radius: 10)),
      _red,
      5,
    )
    ..fill(
      Path()
        ..moveTo(-24, -14)
        ..lineTo(20, -14)
        ..cubicTo(20, 14, 14, 26, -2, 26)
        ..cubicTo(-18, 26, -24, 14, -24, -14),
      _red,
    )
    ..fill(oval(-2, -14, 44, 10), _cream)
    ..fill(oval(-2, -13, 36, 6), _brown)
    ..fill(box(-2, 31, 46, 5, 3), _ink);
}

void _heart(StickerInk ink) {
  ink
    ..fill(
      Path()
        ..moveTo(0, 29)
        ..cubicTo(-46, 0, -30, -34, -10, -28)
        ..quadraticBezierTo(-3, -26, 0, -17)
        ..quadraticBezierTo(3, -26, 10, -28)
        ..cubicTo(30, -34, 46, 0, 0, 29),
      _red,
    )
    ..line(curve(-20, -8, -20, -18, -11, -19), _cream, 4);
}

void _strawberry(StickerInk ink) {
  ink.fill(
    Path()
      ..moveTo(0, 33)
      ..cubicTo(-24, 22, -36, -8, -20, -16)
      ..quadraticBezierTo(0, -22, 20, -16)
      ..cubicTo(36, -8, 24, 22, 0, 33),
    _red,
  );
  for (final (x, y) in [
    (-14.0, -3.0),
    (0.0, -5.0),
    (14.0, -3.0),
    (-8.0, 8.0),
    (8.0, 8.0),
    (0.0, 20.0),
  ]) {
    ink.fill(oval(x, y, 3, 4.6), _yellow);
  }
  ink
    ..fill(
      lines([
        -22,
        -20,
        -10,
        -21,
        0,
        -30,
        10,
        -21,
        22,
        -20,
        11,
        -11,
        5,
        -14,
        0,
        -6,
        -5,
        -14,
        -11,
        -11,
      ], close: true),
      _green,
    )
    ..line(curve(0, -24, 2, -32, 8, -34), _deep, 3.4);
}

void _plane(StickerInk ink) {
  ink
    ..fill(lines([-34, -2, 34, -28, 6, 28, -6, 8], close: true), _blue)
    ..fill(lines([-6, 8, 34, -28, -8, 26], close: true), _cream)
    ..line(lines([-34, -2, 34, -28, 6, 28, -6, 8, -34, -2]), _ink, 2.2)
    ..line(lines([-6, 8, 34, -28, -8, 26, -6, 8]), _ink, 2.2);
}

void _cake(StickerInk ink) {
  ink
    ..line(lines([0, -14, 0, -24]), _blue, 5)
    ..fill(
      Path()
        ..moveTo(0, -38)
        ..quadraticBezierTo(7, -28, 0, -26)
        ..quadraticBezierTo(-7, -28, 0, -38),
      _yellow,
    )
    ..fill(box(0, 9, 56, 32, 6), _pink)
    ..fill(
      Path()
        ..moveTo(-28, 4)
        ..lineTo(-28, -8)
        ..quadraticBezierTo(-28, -14, -20, -14)
        ..lineTo(20, -14)
        ..quadraticBezierTo(28, -14, 28, -8)
        ..lineTo(28, 4)
        ..quadraticBezierTo(21, 12, 14, 4)
        ..quadraticBezierTo(7, -2, 0, 5)
        ..quadraticBezierTo(-7, 13, -14, 4)
        ..quadraticBezierTo(-21, -2, -28, 4),
      _cream,
    )
    ..fill(box(0, 28, 68, 6, 3), _deep);
}

void _flower(StickerInk ink) {
  for (var i = 0; i < 6; i++) {
    final at = Offset.fromDirection(i * pi / 3 + .5, 19);
    ink.fill(oval(at.dx, at.dy, 24, 24), _pink);
  }
  ink
    ..fill(oval(0, 0, 22, 22), _yellow)
    ..fill(oval(-3, -2, 3, 3), _brown)
    ..fill(oval(4, 0, 3, 3), _brown)
    ..fill(oval(-1, 5, 3, 3), _brown);
}

void _camera(StickerInk ink) {
  ink
    ..fill(box(-10, -19, 20, 10, 3), _ink)
    ..fill(box(0, 3, 64, 40, 8), _deep)
    ..fill(box(0, 4, 64, 14, 0), _green)
    ..fill(oval(0, 5, 30, 30), _cream)
    ..fill(oval(0, 5, 22, 22), _ink)
    ..fill(oval(0, 5, 12, 12), _blue)
    ..fill(oval(24, -9, 6, 6), _yellow);
}

void _cloud(StickerInk ink) {
  ink
    ..fill(
      Path.combine(
        PathOperation.union,
        Path.combine(
          PathOperation.union,
          oval(-14, -2, 30, 30),
          oval(9, -8, 36, 36),
        ),
        box(0, 8, 64, 20, 10),
      ),
      _blue,
    )
    ..line(lines([-16, 25, -19, 32]), _blue, 4)
    ..line(lines([1, 25, -2, 32]), _blue, 4)
    ..line(lines([18, 25, 15, 32]), _blue, 4)
    ..line(curve(-14, 4, -11, 1, -8, 4), _ink, 2)
    ..line(curve(6, 4, 9, 1, 12, 4), _ink, 2)
    ..line(curve(-3, 8, -1, 11, 2, 8), _ink, 2);
}

void _gift(StickerInk ink) {
  ink
    ..line(
      Path()
        ..moveTo(0, -18)
        ..cubicTo(-26, -20, -18, -40, 0, -18)
        ..cubicTo(18, -40, 26, -20, 0, -18),
      _red,
      5,
    )
    ..fill(box(0, 12, 50, 38, 4), _yellow)
    ..fill(box(0, -10, 58, 14, 4), _yellow)
    ..fill(box(0, 8, 10, 46, 0), _red)
    ..line(lines([-25, -2, 25, -2]), _brown, 1.6);
}

void _star(StickerInk ink) {
  ink
    ..line(
      Path()..addPolygon([
        for (var i = 0; i < 10; i++)
          Offset.fromDirection(-pi / 2 + i * pi / 5, i.isEven ? 30 : 15),
      ], true),
      _yellow,
      7,
    )
    ..fill(
      Path()..addPolygon([
        for (var i = 0; i < 10; i++)
          Offset.fromDirection(-pi / 2 + i * pi / 5, i.isEven ? 30 : 15),
      ], true),
      _yellow,
    )
    ..line(curve(-7, -1, -5, -4, -3, -1), _ink, 2)
    ..line(curve(3, -1, 5, -4, 7, -1), _ink, 2)
    ..line(curve(-4, 5, 0, 9, 4, 5), _ink, 2);
}
