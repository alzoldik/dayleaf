import 'dart:math';

import 'package:flutter/material.dart';

part 'cute_icon_tasks.dart';

/// The app's own icons, drawn on a square of 24 units: soft colours, a thick ink
/// line and a small face where there is room for one.
enum CuteIcon {
  month(_drawMonth),
  week(_drawWeek),
  day(_drawDay),
  palette(_drawPalette),
  brush(_drawBrush),
  add(_drawAdd),
  close(_drawClose),
  undo(_drawUndo),
  redo(_drawRedo),
  check(_drawCheck),
  back(_drawBack),
  trash(_drawTrash),
  show(_drawShow),
  hide(_drawHide),
  swap(_drawSwap),
  repeat(_drawRepeat),
  text(_drawText),
  sticker(_drawSticker),
  washi(_drawWashi),
  pencil(_drawPencil),
  camera(_drawCamera),
  photo(_drawPhoto),
  sun(_drawSun),
  partly(_drawPartly),
  cloud(_drawCloud),
  rain(_drawRain),
  sunrise(_drawSunrise),
  sunset(_drawSunset),
  moon(_drawMoon),
  leaf(_drawLeaf),
  oops(_drawOops),
  language(_drawLanguage),
  bell(_drawBell),
  dumbbell(_drawDumbbell),
  laptop(_drawLaptop),
  house(_drawHouse),
  people(_drawPeople),
  cup(_drawCup),
  heart(_drawHeart);

  const CuteIcon(this._draw);

  final void Function(_Pen) _draw;

  /// These point along the direction of reading.
  bool get _turns => this == back || this == undo || this == redo;

  /// Draws around the middle, [size] wide.
  void paint(Canvas canvas, double size, IconInks inks) {
    canvas
      ..save()
      ..scale(size / 24)
      ..translate(-12, -12);
    _draw(_Pen(canvas, inks));
    canvas.restore();
  }
}

class CuteIconView extends StatelessWidget {
  const CuteIconView(this.icon, {super.key, this.size = 27, this.label});

  final CuteIcon icon;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: CustomPaint(
      size: Size.square(size),
      painter: _IconPainter(
        icon,
        IconInks.of(context),
        icon._turns && Directionality.of(context) == TextDirection.rtl,
      ),
    ),
  );
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.icon, this.inks, this.mirrored);

  final CuteIcon icon;
  final IconInks inks;
  final bool mirrored;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    if (mirrored) canvas.scale(-1, 1);
    icon.paint(canvas, size.width, inks);
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.icon != icon || old.inks != inks || old.mirrored != mirrored;
}

/// Who looks out of an icon. Tools have no face.
enum IconFace { smile, fangs, none }

/// The small sign on some icons.
enum IconCharm { heart, drop, nut, star }

/// What the icons of a calendar are painted with.
class IconInks extends ThemeExtension<IconInks> {
  const IconInks({
    required this.ink,
    required this.red,
    required this.pink,
    required this.yellow,
    required this.green,
    required this.mint,
    required this.blue,
    required this.lilac,
    required this.cream,
    required this.wood,
    this.face = IconFace.smile,
    this.charm = IconCharm.heart,
  });

  static IconInks of(BuildContext context) =>
      Theme.of(context).extension<IconInks>()!;

  final Color ink;
  final Color red;
  final Color pink;
  final Color yellow;
  final Color green;
  final Color mint;
  final Color blue;
  final Color lilac;
  final Color cream;
  final Color wood;
  final IconFace face;
  final IconCharm charm;

  /// The face of these icons on something else, around the middle.
  void paintFace(Canvas canvas, double size) =>
      _Pen(canvas, this).face(0, 0, size, false);

  @override
  IconInks copyWith({Color? ink, Color? cream}) => IconInks(
    ink: ink ?? this.ink,
    red: red,
    pink: pink,
    yellow: yellow,
    green: green,
    mint: mint,
    blue: blue,
    lilac: lilac,
    cream: cream ?? this.cream,
    wood: wood,
    face: face,
    charm: charm,
  );

  @override
  IconInks lerp(IconInks? other, double t) {
    if (other == null || t == 0) return this;
    if (t == 1) return other;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return IconInks(
      ink: mix(ink, other.ink),
      red: mix(red, other.red),
      pink: mix(pink, other.pink),
      yellow: mix(yellow, other.yellow),
      green: mix(green, other.green),
      mint: mix(mint, other.mint),
      blue: mix(blue, other.blue),
      lilac: mix(lilac, other.lilac),
      cream: mix(cream, other.cream),
      wood: mix(wood, other.wood),
      face: t < .5 ? face : other.face,
      charm: t < .5 ? charm : other.charm,
    );
  }
}

class _Pen {
  _Pen(this.c, this.k);
  final Canvas c;

  /// The colours.
  final IconInks k;
  Paint _s(Color k, double w) => Paint()
    ..color = k
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  void shape(Path p, Color f, [double w = 1.7]) {
    c.drawPath(p, Paint()..color = f);
    c.drawPath(p, _s(k.ink, w));
  }

  void fill(Path p, Color f) => c.drawPath(p, Paint()..color = f);
  void line(Path p, [double w = 1.7, Color? f]) =>
      c.drawPath(p, _s(f ?? k.ink, w));

  /// A thick coloured line with an edge of ink.
  void rope(Path p, Color f, [double w = 3.2]) {
    c.drawPath(p, _s(k.ink, w + 3));
    c.drawPath(p, _s(f, w));
  }

  void face(double x, double y, [double s = 1, bool blush = true]) {
    switch (k.face) {
      case IconFace.none:
        return;
      case IconFace.fangs:
        return _fangs(x, y, s);
      case IconFace.smile:
        break;
    }
    dot(x - 2.3 * s, y, .85 * s, k.ink);
    dot(x + 2.3 * s, y, .85 * s, k.ink);
    line(
      _bend(x - 1.1 * s, y + 1.1 * s, x, y + 2.3 * s, x + 1.1 * s, y + 1.1 * s),
      1.1 * s,
    );
    if (blush) {
      cheek(x - 4.1 * s, y + 1.4 * s, .95 * s);
      cheek(x + 4.1 * s, y + 1.4 * s, .95 * s);
    }
  }

  void cheek(double x, double y, double r) {
    if (k.face == IconFace.smile) dot(x, y, r, const Color(0xAAF08A92));
  }

  void _fangs(double x, double y, double s) {
    dot(x - 2.4 * s, y - .2 * s, s, k.ink);
    dot(x + 2.4 * s, y - .2 * s, s, k.ink);
    line(
      _bend(x - 2.4 * s, y + 1.8 * s, x, y + 3 * s, x + 2.4 * s, y + 1.8 * s),
      s,
    );
    for (final side in [-s, s]) {
      fill(
        _line([
          x + side * .7,
          y + 2.3 * s,
          x + side * 2,
          y + 2 * s,
          x + side * 1.4,
          y + 4.5 * s,
        ], true),
        k.ink,
      );
    }
  }

  void charm(double x, double y, [double s = 1]) => fill(switch (k.charm) {
    IconCharm.heart => _heart(x, y, s),
    IconCharm.drop => _drop(x, y - .25 * s, s),
    IconCharm.nut => Path.combine(
      PathOperation.difference,
      _star(x, y - .25 * s, 6, 3.4 * s),
      _oval(x, y - .25 * s, 1.3 * s),
    ),
    IconCharm.star => _star(x, y - .25 * s, 8, 3.4 * s, 2.1 * s),
  }, k.red);

  void dot(double x, double y, double r, Color f) =>
      c.drawCircle(Offset(x, y), r, Paint()..color = f);
  void shine(Path p) => line(p, 1.3, const Color(0xCCFFFFFF));
}

Path _bend(double a, double b, double x, double y, double e, double f) => Path()
  ..moveTo(a, b)
  ..quadraticBezierTo(x, y, e, f);
Path _line(List<double> p, [bool close = false]) => Path()
  ..addPolygon([
    for (var i = 0; i < p.length; i += 2) Offset(p[i], p[i + 1]),
  ], close);
Path _box(double x, double y, double w, double h, double k) => Path()
  ..addRRect(
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(k)),
  );
Path _oval(double x, double y, double k, [double? h]) => Path()
  ..addOval(
    Rect.fromCenter(center: Offset(x, y), width: k * 2, height: (h ?? k) * 2),
  );
Path _heart(double x, double y, double s) => Path()
  ..moveTo(x, y + 3 * s)
  ..cubicTo(x - 5.4 * s, y - .6 * s, x - 2.6 * s, y - 4.4 * s, x, y - 1.6 * s)
  ..cubicTo(x + 2.6 * s, y - 4.4 * s, x + 5.4 * s, y - .6 * s, x, y + 3 * s)
  ..close();
Path _drop(double x, double y, double s) => Path()
  ..moveTo(x, y - 3.6 * s)
  ..cubicTo(x + 3.4 * s, y + .2 * s, x + 2.8 * s, y + 3.2 * s, x, y + 3.2 * s)
  ..cubicTo(x - 2.8 * s, y + 3.2 * s, x - 3.4 * s, y + .2 * s, x, y - 3.6 * s)
  ..close();

/// With as many ends, or with as many even sides when they reach as far as the
/// rest.
Path _star(double x, double y, int ends, double out, [double? back]) =>
    Path()..addPolygon([
      for (var i = 0; i < (back == null ? ends : ends * 2); i++)
        Offset(x, y) +
            Offset.fromDirection(
              -pi / 2 + i * (back == null ? 2 : 1) * pi / ends,
              i.isOdd ? back ?? out : out,
            ),
    ], true);
Path _puff(double x, double y, [double s = 1]) => Path()
  ..moveTo(x - 6.5 * s, y + 5 * s)
  ..cubicTo(
    x - 11.5 * s,
    y + 5 * s,
    x - 11 * s,
    y - 2.5 * s,
    x - 6.2 * s,
    y - 2 * s,
  )
  ..cubicTo(
    x - 5.4 * s,
    y - 8.5 * s,
    x + 4 * s,
    y - 9 * s,
    x + 5 * s,
    y - 2.6 * s,
  )
  ..cubicTo(
    x + 10.8 * s,
    y - 3 * s,
    x + 11 * s,
    y + 5 * s,
    x + 6 * s,
    y + 5 * s,
  )
  ..close();
void _rays(
  _Pen i,
  double x,
  double y,
  double a,
  double b,
  int n, [
  double from = 0,
  double to = 2 * pi,
]) {
  for (var k = 0; k < n; k++) {
    final d = Offset.fromDirection(
      from + (to - from) * k / (to - from > 6 ? n : n - 1),
    );
    i.rope(
      _line([x + d.dx * a, y + d.dy * a, x + d.dx * b, y + d.dy * b]),
      i.k.yellow,
      1.4,
    );
  }
}

void _drawMonth(_Pen i) {
  i.shape(_box(2.5, 2.5, 8.5, 8.5, 3), i.k.pink);
  i.shape(_box(13, 2.5, 8.5, 8.5, 3), i.k.yellow);
  i.shape(_box(2.5, 13, 8.5, 8.5, 3), i.k.blue);
  i.shape(_box(13, 13, 8.5, 8.5, 3), i.k.mint);
  i.charm(6.75, 7, .75);
}

void _drawWeek(_Pen i) {
  for (final (y, k) in [(2.6, i.k.pink), (9.2, i.k.yellow), (15.8, i.k.blue)]) {
    i.shape(_box(2.5, y, 19, 5.6, 2.8), k);
    i.dot(6, y + 2.8, 1, i.k.ink);
  }
  i.line(_line([9.5, 5.4, 16, 5.4]), 1.3);
  i.line(_line([9.5, 12, 18, 12]), 1.3);
  i.line(_line([9.5, 18.6, 14.5, 18.6]), 1.3);
}

void _drawDay(_Pen i) {
  i.shape(_box(3, 4.2, 18, 17.3, 4.5), i.k.cream);
  i.shape(
    Path()..addRRect(
      RRect.fromLTRBAndCorners(
        3,
        4.2,
        21,
        9.4,
        topLeft: const Radius.circular(4.5),
        topRight: const Radius.circular(4.5),
      ),
    ),
    i.k.green,
  );
  i.rope(_line([8, 2.8, 8, 5.4]), i.k.cream, 1.1);
  i.rope(_line([16, 2.8, 16, 5.4]), i.k.cream, 1.1);
  i.k.face == IconFace.none ? i.charm(12, 15.6, 1.27) : i.face(12, 14, 1.05);
}

void _drawPalette(_Pen i) {
  final p = Path()
    ..moveTo(12, 2.6)
    ..cubicTo(4.5, 2.4, 1.4, 8.6, 2.6, 14)
    ..cubicTo(3.8, 19.6, 9, 22.4, 12, 21)
    ..cubicTo(14.6, 19.8, 11.6, 17.2, 13.6, 15.6)
    ..cubicTo(15.8, 13.8, 21, 17.4, 21.7, 11.6)
    ..cubicTo(22.2, 6.6, 18, 2.8, 12, 2.6)
    ..close();
  i.shape(p, i.k.wood);
  i.dot(7, 8.6, 1.9, i.k.red);
  i.dot(12, 6.3, 1.9, i.k.yellow);
  i.dot(17, 8.4, 1.9, i.k.blue);
  i.dot(6.3, 14, 1.9, i.k.green);
  i.shape(_oval(9.9, 17.3, 1.4), i.k.cream, 1.2);
}

void _drawBrush(_Pen i) {
  i.rope(_line([20, 3.6, 12.5, 12]), i.k.yellow, 3);
  i.rope(_line([12.4, 12.1, 10.8, 13.8]), i.k.cream, 3.4);
  i.shape(
    Path()
      ..moveTo(8.8, 12.4)
      ..cubicTo(4.4, 12.6, 5.6, 18, 2.4, 19.6)
      ..cubicTo(6.4, 22.6, 13, 20.6, 12.4, 15.8)
      ..close(),
    i.k.red,
  );
  i.shine(_bend(6.8, 17.8, 8.2, 16.8, 8.4, 15.2));
}

void _drawAdd(_Pen i) {
  i.rope(_line([12, 5, 12, 19]), i.k.green, 4.6);
  i.rope(_line([5, 12, 19, 12]), i.k.green, 4.6);
  i.line(_line([12, 5, 12, 19]), 4.6, i.k.green);
  i.shine(_line([6, 11, 8.6, 11]));
  i.shine(_line([11, 5.6, 11, 8.2]));
}

void _drawClose(_Pen i) {
  i.rope(_line([6, 6, 18, 18]), i.k.pink, 3.8);
  i.rope(_line([18, 6, 6, 18]), i.k.pink, 3.8);
  i.line(_line([6, 6, 18, 18]), 3.8, i.k.pink);
  i.shine(_line([6, 5.4, 8, 7.4]));
}

void _drawUndo(_Pen i) => _curl(i, i.k.blue);

void _drawRedo(_Pen i) {
  i.c.save();
  i.c.translate(24, 0);
  i.c.scale(-1, 1);
  _curl(i, i.k.lilac);
  i.c.restore();
}

void _drawCheck(_Pen i) {
  i.shape(_oval(12, 12, 9.6), i.k.mint);
  i.rope(_line([7.4, 12.6, 10.8, 15.9, 16.8, 8.8]), i.k.cream, 1.9);
}

void _drawBack(_Pen i) {
  i.rope(_line([18.6, 12, 6, 12]), i.k.yellow, 3.2);
  i.rope(_line([11, 6.4, 5.4, 12, 11, 17.6]), i.k.yellow, 3.2);
  i.line(_line([18.6, 12, 7, 12]), 3.2, i.k.yellow);
}

void _drawTrash(_Pen i) {
  i.shape(
    Path()
      ..moveTo(5, 8.6)
      ..lineTo(6.3, 19.4)
      ..quadraticBezierTo(6.6, 21.6, 8.8, 21.6)
      ..lineTo(15.2, 21.6)
      ..quadraticBezierTo(17.4, 21.6, 17.7, 19.4)
      ..lineTo(19, 8.6)
      ..close(),
    i.k.blue,
  );
  i.c.save();
  i.c.translate(12, 6);
  i.c.rotate(-.13);
  i.line(_bend(-2.4, -1.6, 0, -4.8, 2.4, -1.6), 1.6);
  i.shape(_box(-9, -1.9, 18, 3.9, 1.9), i.k.pink);
  i.c.restore();
  i.face(12, 13.6, .95);
}

void _drawShow(_Pen i) {
  i.shape(
    Path()
      ..moveTo(1.8, 12.6)
      ..quadraticBezierTo(12, 1.8, 22.2, 12.6)
      ..quadraticBezierTo(12, 22.4, 1.8, 12.6)
      ..close(),
    i.k.cream,
  );
  i.shape(_oval(12, 12.2, 4), i.k.blue, 1.4);
  i.dot(12, 12.2, 2, i.k.ink);
  i.dot(13.3, 10.9, .95, i.k.cream);
  i.line(_line([5, 6.4, 6.4, 8]));
  i.line(_line([12, 3.4, 12, 5.4]));
  i.line(_line([19, 6.4, 17.6, 8]));
}

void _drawHide(_Pen i) {
  i.line(_bend(2.4, 10.4, 12, 19, 21.6, 10.4), 2);
  i.line(_line([5.6, 14.2, 4.2, 16.6]));
  i.line(_line([12, 15.4, 12, 18.6]));
  i.line(_line([18.4, 14.2, 19.8, 16.6]));
  i.line(_line([8.7, 15.1, 8, 17.8]));
  i.line(_line([15.3, 15.1, 16, 17.8]));
  i.cheek(4, 8, 1.4);
  i.cheek(20, 8, 1.4);
}

void _drawSwap(_Pen i) {
  i.rope(_line([4, 8, 19, 8]), i.k.red, 2.2);
  i.rope(_line([15, 4, 19.4, 8, 15, 12]), i.k.red, 2.2);
  i.line(_line([4, 8, 18.6, 8]), 2.2, i.k.red);
  i.rope(_line([20, 16.4, 5, 16.4]), i.k.blue, 2.2);
  i.rope(_line([9, 12.6, 4.6, 16.4, 9, 20.4]), i.k.blue, 2.2);
  i.line(_line([20, 16.4, 5.4, 16.4]), 2.2, i.k.blue);
}

void _drawRepeat(_Pen i) {
  i.rope(
    Path()..addArc(
      Rect.fromCircle(center: const Offset(12, 12), radius: 7.6),
      -2.5,
      5.1,
    ),
    i.k.lilac,
    2.4,
  );
  i.rope(_line([3.2, 3.6, 5.6, 7.9, 10.2, 6.6]), i.k.lilac, 1.8);
  i.charm(12, 12.2, .95);
}

void _drawText(_Pen i) {
  i.rope(_line([5, 6.4, 5, 5, 19, 5, 19, 6.4]), i.k.red, 2.8);
  i.rope(_line([12, 5, 12, 19]), i.k.red, 2.8);
  i.line(_line([5, 5, 19, 5]), 2.8, i.k.red);
  i.rope(_line([9, 19, 15, 19]), i.k.red, 2.2);
}

void _drawSticker(_Pen i) {
  final p = Path()
    ..moveTo(12, 2.4)
    ..cubicTo(17.6, 2.4, 21.6, 6.6, 21.6, 12)
    ..cubicTo(21.6, 13.2, 21.2, 14, 20.8, 14.8)
    ..lineTo(14.6, 21)
    ..cubicTo(6.6, 22.6, 2.4, 17.6, 2.4, 12)
    ..cubicTo(2.4, 6.6, 6.4, 2.4, 12, 2.4)
    ..close();
  i.shape(p, i.k.yellow);
  i.shape(
    Path()
      ..moveTo(20.8, 14.8)
      ..cubicTo(16.4, 13.8, 13.6, 16.4, 14.6, 21)
      ..close(),
    i.k.cream,
    1.5,
  );
  i.face(10.4, 9.8, 1.15);
}

void _drawWashi(_Pen i) {
  i.shape(
    Path()
      ..moveTo(10.5, 14.4)
      ..lineTo(21.4, 14.4)
      ..lineTo(20.2, 16.3)
      ..lineTo(21.4, 18.2)
      ..lineTo(20.2, 20)
      ..lineTo(21.4, 21.6)
      ..lineTo(10.5, 21.6)
      ..close(),
    i.k.pink,
  );
  i.shape(_oval(10, 12, 8.6, 9.6), i.k.pink);
  i.shape(_oval(10, 12, 4.4, 5), i.k.cream);
  for (final a in [-2.2, -.9, .5, 2.0]) {
    final d = Offset.fromDirection(a);
    i.dot(10 + d.dx * 6.5, 12 + d.dy * 7.3, 1, i.k.red);
  }
  i.dot(17.6, 18, 1, i.k.red);
}

void _drawPencil(_Pen i) {
  i.c.save();
  i.c.translate(12, 12);
  i.c.rotate(pi / 4);
  i.shape(_box(-3.2, -11, 6.4, 5, 2), i.k.pink);
  i.shape(_line([-3.2, -7.4, 3.2, -7.4, 3.2, 5, -3.2, 5], true), i.k.yellow);
  i.shape(_line([-3.2, 5, 3.2, 5, 0, 11], true), i.k.cream);
  i.fill(_line([-1, 9.1, 1, 9.1, 0, 11], true), i.k.ink);
  i.line(_line([0, -6, 0, 3.6]), 1);
  i.c.restore();
}

void _drawCamera(_Pen i) {
  i.shape(_box(8, 3.2, 8, 5, 2), i.k.lilac);
  i.shape(_box(2.2, 6, 19.6, 14.8, 4.6), i.k.lilac);
  i.shape(_oval(12, 13.4, 5.2), i.k.cream);
  i.shape(_oval(12, 13.4, 2.9), i.k.blue, 1.3);
  i.dot(13, 12.4, .9, i.k.cream);
  i.dot(18.6, 9.2, 1, i.k.red);
}

void _drawPhoto(_Pen i) {
  i.c.save();
  i.c.translate(12, 12);
  i.c.rotate(-.1);
  i.shape(_box(-9.4, -9, 18.8, 18, 3), i.k.cream);
  i.shape(_box(-7, -6.8, 14, 10.6, 1.6), i.k.blue, 1.3);
  i.fill(
    _line([-6.4, 3.2, -2, -2, 1, 1.2, 3.2, -.6, 6.4, 3.2], true),
    i.k.green,
  );
  i.dot(3.2, -3.8, 1.5, i.k.yellow);
  i.charm(0, 6.2, .5);
  i.c.restore();
}

void _drawSun(_Pen i) {
  _rays(i, 12, 12, 9, 10.6, 8);
  i.shape(_oval(12, 12, 6.6), i.k.yellow);
  i.face(12, 11.6, .95);
}

void _drawPartly(_Pen i) {
  _rays(i, 15.5, 8.5, 7, 8.2, 5, -2.6, .7);
  i.shape(_oval(15.5, 8.5, 4.8), i.k.yellow);
  i.shape(_puff(10.6, 15.6, .92), i.k.cream);
  i.face(10.4, 15.4, .85);
}

void _drawCloud(_Pen i) {
  i.shape(_puff(12, 13.4, 1.02), i.k.cream);
  i.face(12, 13.2, .95);
}

void _drawRain(_Pen i) {
  i.shape(_puff(12, 9.8, 1), i.k.blue);
  i.face(12, 9.6, .92);
  for (final x in [7.0, 12.0, 17.0]) {
    i.rope(_line([x + .5, 18, x - .5, 20.6]), i.k.blue, 1.2);
  }
}

void _drawSunrise(_Pen i) {
  _rays(i, 12, 16, 8.2, 9.8, 5, -pi, 0);
  i.shape(
    Path()
      ..addArc(
        Rect.fromCircle(center: const Offset(12, 16), radius: 5.8),
        -pi,
        pi,
      )
      ..close(),
    i.k.yellow,
  );
  i.dot(10.2, 13.8, .8, i.k.ink);
  i.dot(13.8, 13.8, .8, i.k.ink);
  i.rope(_line([3, 18.6, 21, 18.6]), i.k.mint, 1.6);
}

void _drawSunset(_Pen i) {
  i.shape(
    Path()
      ..addArc(
        Rect.fromCircle(center: const Offset(12, 15.6), radius: 7.4),
        -pi,
        pi,
      )
      ..close(),
    i.k.red,
  );
  i.line(_bend(8.4, 12.4, 9.5, 13.6, 10.6, 12.4), 1.2);
  i.line(_bend(13.4, 12.4, 14.5, 13.6, 15.6, 12.4), 1.2);
  i.rope(_line([2.6, 18.2, 21.4, 18.2]), i.k.lilac, 1.6);
  i.dot(5, 5, 1, i.k.yellow);
  i.dot(19, 6.4, 1.2, i.k.yellow);
}

void _curl(_Pen i, Color k) {
  final p = Path()
    ..moveTo(5, 9)
    ..lineTo(13.4, 9)
    ..cubicTo(20.8, 9, 20.8, 19, 13.4, 19)
    ..lineTo(9.4, 19);
  i.rope(p, k, 3);
  i.rope(_line([9.2, 4.8, 4.8, 9, 9.2, 13.2]), k, 3);
  i.line(p, 3, k);
}

void _drawMoon(_Pen i) {
  i.shape(
    Path()
      ..moveTo(14.6, 2.8)
      ..cubicTo(3.6, 1.6, -.4, 14.4, 7.4, 19.8)
      ..cubicTo(12.6, 23.2, 19.4, 20.6, 21.2, 15.6)
      ..cubicTo(13.6, 17.6, 9.8, 9.6, 14.6, 2.8)
      ..close(),
    i.k.yellow,
  );
  i.line(_bend(5.2, 12.2, 6.2, 13.3, 7.2, 12.2), 1.1);
  i.line(_bend(9, 13.4, 10, 14.5, 11, 13.4), 1.1);
  i.line(_bend(6.8, 15.6, 7.8, 16.9, 9, 16.2), 1.1);
}

/// The leaf from the app's icon.
void _drawLeaf(_Pen i) {
  i.rope(_line([3.2, 21, 7, 17]), i.k.red, 1.6);
  i.shape(leafBody(), i.k.red);
  i.face(12.6, 10.6, 1.05);
}

/// Around 16 units wide, its stem at the lower left.
Path leafBody() => Path()
  ..moveTo(6.4, 17.6)
  ..cubicTo(2.4, 11.6, 6, 3.6, 21, 3)
  ..cubicTo(21.6, 14.6, 14.6, 21.4, 6.4, 17.6)
  ..close();

void _drawOops(_Pen i) {
  i.shape(_oval(12, 12, 9.4), i.k.yellow);
  i.dot(8.8, 11, 1.1, i.k.ink);
  i.dot(15.2, 11, 1.1, i.k.ink);
  i.line(_bend(9.6, 16.6, 12, 14.2, 14.4, 16.6), 1.4);
  i.c.save();
  i.c.translate(16.6, 5.4);
  i.c.rotate(.6);
  i.shape(_box(-4.4, -1.9, 8.8, 3.8, 1.9), i.k.pink, 1.3);
  i.c.restore();
}

/// Two that talk: one says A and the other ع.
void _drawLanguage(_Pen p) {
  p
    ..shape(
      _box(1.6, 2.2, 12.6, 10.4, 3.8)
        ..addPath(_line([4.4, 12, 4.2, 15.4, 7.8, 12.4], true), Offset.zero),
      p.k.blue,
    )
    ..fill(_line([4.9, 11.2, 5, 13.6, 7.4, 11.6], true), p.k.blue)
    ..line(_line([5.5, 10, 7.9, 4.9, 10.3, 10]), 1.6)
    ..line(_line([6.5, 8.3, 9.3, 8.3]), 1.4)
    ..shape(_box(9.8, 9.4, 12.6, 11.4, 3.9), p.k.yellow)
    ..line(
      Path()
        ..moveTo(17.9, 12.2)
        ..cubicTo(15.9, 11.2, 14.1, 12.6, 14.9, 13.9)
        ..cubicTo(15.4, 14.7, 16.9, 14.5, 18.1, 14.2)
        ..cubicTo(14.7, 14.7, 13.1, 16.4, 14, 17.8)
        ..cubicTo(14.8, 19, 17, 18.8, 18.5, 18),
      1.6,
    );
}
