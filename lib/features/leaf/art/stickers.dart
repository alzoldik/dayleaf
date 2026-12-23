import 'dart:math';
import 'dart:ui';

const _ink = Color(0xFF24332C);
const _red = Color(0xFFE2563A);
const _pink = Color(0xFFF2A0AC);
const _yellow = Color(0xFFF6C644);
const _green = Color(0xFF6FA35F);
const _deep = Color(0xFF3B7258);
const _blue = Color(0xFF7DB4DB);
const _cream = Color(0xFFFFF3DC);
const _brown = Color(0xFFA06A45);

/// Stickers, drawn in a square of 80 units around the middle.
enum Sticker {
  leaf(_leaf),
  sun(_sun),
  coffee(_coffee),
  heart(_heart),
  strawberry(_strawberry),
  plane(_plane),
  cake(_cake),
  flower(_flower),
  camera(_camera),
  cloud(_cloud),
  gift(_gift),
  star(_star);

  const Sticker(this._paint);

  final void Function(_Ink) _paint;

  static Sticker? named(String name) => values.asNameMap()[name];
}

const stickerSize = 80.0;

/// Cut out with a white edge, and with a shadow as deep as it is lifted.
void paintSticker(Canvas canvas, Sticker sticker, {double lift = 0}) {
  final bounds = Rect.fromCircle(center: Offset.zero, radius: 60);
  canvas
    ..saveLayer(
      bounds.shift(Offset(0, 1.5 + lift * 8)),
      Paint()
        ..colorFilter = ColorFilter.mode(
          const Color(0xFF1D2A24).withValues(alpha: .26 - lift * .08),
          BlendMode.srcIn,
        )
        ..imageFilter = ImageFilter.blur(
          sigmaX: 1.4 + lift * 5,
          sigmaY: 1.4 + lift * 5,
        ),
    )
    ..translate(0, 1.5 + lift * 8);
  sticker._paint(_Ink(canvas, edge: true));
  canvas.restore();
  sticker._paint(_Ink(canvas, edge: true));
  sticker._paint(_Ink(canvas));
}

/// Draws shapes, or only the white paper around them.
class _Ink {
  _Ink(this.canvas, {this.edge = false});

  final Canvas canvas;
  final bool edge;

  void fill(Path path, Color color) {
    if (edge) return _cut(path, 9);
    canvas.drawPath(path, Paint()..color = color);
  }

  void line(Path path, Color color, [double width = 3]) {
    if (edge) return _cut(path, 9 + width);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _cut(Path path, double width) {
    const white = Color(0xFFFFFFFF);
    canvas
      ..drawPath(path, Paint()..color = white)
      ..drawPath(
        path,
        Paint()
          ..color = white
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
  }
}

Path _oval(double x, double y, double w, double h) =>
    Path()..addOval(Rect.fromCenter(center: Offset(x, y), width: w, height: h));

Path _box(double x, double y, double w, double h, [double radius = 4]) =>
    Path()..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, y), width: w, height: h),
        Radius.circular(radius),
      ),
    );

Path _lines(List<double> p, {bool close = false}) => Path()
  ..addPolygon([
    for (var i = 0; i + 1 < p.length; i += 2) Offset(p[i], p[i + 1]),
  ], close);

Path _curve(double x1, double y1, double cx, double cy, double x2, double y2) =>
    Path()
      ..moveTo(x1, y1)
      ..quadraticBezierTo(cx, cy, x2, y2);

void _leaf(_Ink ink) {
  final blade = Path()
    ..moveTo(-24, 22)
    ..cubicTo(-34, -14, -6, -34, 30, -30)
    ..cubicTo(34, 4, 12, 32, -24, 22);
  ink
    ..line(_curve(-32, 32, -28, 24, -22, 20), _deep, 4)
    ..fill(blade, _green)
    ..line(_curve(-22, 20, -2, -4, 22, -22), _deep, 2.6)
    ..line(_curve(-10, 7, -14, -4, -12, -12), _deep, 2)
    ..line(_curve(2, -5, -2, -14, 0, -20), _deep, 2)
    ..line(_curve(-6, 4, 6, 10, 14, 8), _deep, 2)
    ..line(_curve(8, -10, 16, -4, 24, -6), _deep, 2);
}

void _sun(_Ink ink) {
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
    ..fill(_oval(0, 0, 40, 40), _yellow)
    ..fill(_oval(-10, 5, 7, 4), _pink)
    ..fill(_oval(10, 5, 7, 4), _pink)
    ..line(_curve(-9, -3, -6, -6, -3, -3), _ink, 2)
    ..line(_curve(3, -3, 6, -6, 9, -3), _ink, 2)
    ..line(_curve(-4, 5, 0, 9, 4, 5), _ink, 2);
}

void _coffee(_Ink ink) {
  ink
    ..line(_curve(-7, -22, -12, -28, -6, -34), _brown, 2.6)
    ..line(_curve(5, -22, 0, -28, 6, -34), _brown, 2.6)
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
    ..fill(_oval(-2, -14, 44, 10), _cream)
    ..fill(_oval(-2, -13, 36, 6), _brown)
    ..fill(_box(-2, 31, 46, 5, 3), _ink);
}

void _heart(_Ink ink) {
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
    ..line(_curve(-20, -8, -20, -18, -11, -19), _cream, 4);
}

void _strawberry(_Ink ink) {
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
    ink.fill(_oval(x, y, 3, 4.6), _yellow);
  }
  ink
    ..fill(
      _lines([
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
    ..line(_curve(0, -24, 2, -32, 8, -34), _deep, 3.4);
}

void _plane(_Ink ink) {
  ink
    ..fill(_lines([-34, -2, 34, -28, 6, 28, -6, 8], close: true), _blue)
    ..fill(_lines([-6, 8, 34, -28, -8, 26], close: true), _cream)
    ..line(_lines([-34, -2, 34, -28, 6, 28, -6, 8, -34, -2]), _ink, 2.2)
    ..line(_lines([-6, 8, 34, -28, -8, 26, -6, 8]), _ink, 2.2);
}

void _cake(_Ink ink) {
  ink
    ..line(_lines([0, -14, 0, -24]), _blue, 5)
    ..fill(
      Path()
        ..moveTo(0, -38)
        ..quadraticBezierTo(7, -28, 0, -26)
        ..quadraticBezierTo(-7, -28, 0, -38),
      _yellow,
    )
    ..fill(_box(0, 9, 56, 32, 6), _pink)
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
    ..fill(_box(0, 28, 68, 6, 3), _deep);
}

void _flower(_Ink ink) {
  for (var i = 0; i < 6; i++) {
    final at = Offset.fromDirection(i * pi / 3 + .5, 19);
    ink.fill(_oval(at.dx, at.dy, 24, 24), _pink);
  }
  ink
    ..fill(_oval(0, 0, 22, 22), _yellow)
    ..fill(_oval(-3, -2, 3, 3), _brown)
    ..fill(_oval(4, 0, 3, 3), _brown)
    ..fill(_oval(-1, 5, 3, 3), _brown);
}

void _camera(_Ink ink) {
  ink
    ..fill(_box(-10, -19, 20, 10, 3), _ink)
    ..fill(_box(0, 3, 64, 40, 8), _deep)
    ..fill(_box(0, 4, 64, 14, 0), _green)
    ..fill(_oval(0, 5, 30, 30), _cream)
    ..fill(_oval(0, 5, 22, 22), _ink)
    ..fill(_oval(0, 5, 12, 12), _blue)
    ..fill(_oval(24, -9, 6, 6), _yellow);
}

void _cloud(_Ink ink) {
  ink
    ..fill(
      Path.combine(
        PathOperation.union,
        Path.combine(
          PathOperation.union,
          _oval(-14, -2, 30, 30),
          _oval(9, -8, 36, 36),
        ),
        _box(0, 8, 64, 20, 10),
      ),
      _blue,
    )
    ..line(_lines([-16, 25, -19, 32]), _blue, 4)
    ..line(_lines([1, 25, -2, 32]), _blue, 4)
    ..line(_lines([18, 25, 15, 32]), _blue, 4)
    ..line(_curve(-14, 4, -11, 1, -8, 4), _ink, 2)
    ..line(_curve(6, 4, 9, 1, 12, 4), _ink, 2)
    ..line(_curve(-3, 8, -1, 11, 2, 8), _ink, 2);
}

void _gift(_Ink ink) {
  ink
    ..line(
      Path()
        ..moveTo(0, -18)
        ..cubicTo(-26, -20, -18, -40, 0, -18)
        ..cubicTo(18, -40, 26, -20, 0, -18),
      _red,
      5,
    )
    ..fill(_box(0, 12, 50, 38, 4), _yellow)
    ..fill(_box(0, -10, 58, 14, 4), _yellow)
    ..fill(_box(0, 8, 10, 46, 0), _red)
    ..line(_lines([-25, -2, 25, -2]), _brown, 1.6);
}

void _star(_Ink ink) {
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
    ..line(_curve(-7, -1, -5, -4, -3, -1), _ink, 2)
    ..line(_curve(3, -1, 5, -4, 7, -1), _ink, 2)
    ..line(_curve(-4, 5, 0, 9, 4, 5), _ink, 2);
}
