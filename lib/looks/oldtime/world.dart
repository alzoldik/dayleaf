import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/looks/art/lit_ink.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/oldtime/corniche.dart';
import 'package:dayleaf/looks/oldtime/shapes.dart';
import 'package:dayleaf/looks/oldtime/streets.dart';
import 'package:dayleaf/looks/world.dart';

const _skyTop = Hours(0xFFE8A37E, 0xFF8CC3BC, 0xFFDC6B41, 0xFF17293E);
const _skyLow = Hours(0xFFFBE7BC, 0xFFF7EDCF, 0xFFFAD486, 0xFF4F6F7C);
const _cloudTint = Hours(0x99FFF0D2, 0xBFFFF8E6, 0x80FFE3B0, 0x24BFD3D6);
const _far = Hours(0xFFD39A7C, 0xFFB4C9AE, 0xFFC4633E, 0xFF2C4657);
const _near = Hours(0xFFB4765C, 0xFF8FAF9A, 0xFF9E452C, 0xFF203749);
const _nile = Hours(0xFF8FA99B, 0xFF5FA39A, 0xFFB5654A, 0xFF1E3D50);
const _shade = Hours(0xFF7A4A44, 0xFF2F6B64, 0xFF7A2F1E, 0xFF12212F);
const _ground = Hours(0xFF24534C, 0xFF246056, 0xFF2C4B40, 0xFF162F3A);

/// The bank of the Nile in Cairo, on some afternoon long ago.
class OldtimeWorld extends World {
  const OldtimeWorld();

  @override
  WorldColors get colors => const WorldColors(
    title: Color(0xFFFFF3D6),
    body: Color(0xFFDDE6D2),
    button: Color(0xFFC4321F),
    onButton: Color(0xFFFFF6E0),
    corner: Color(0xFF2A2018),
  );

  @override
  void paintLand(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :unit, :seconds) = time;
    final skyline = layout.skyline;
    paintSky(canvas, size, time, top: _skyTop, low: _skyLow);
    paintStars(canvas, size, time, ((now - 2.25) / .75).clamp(0, 1));
    _sunAndMoon(canvas, size, time);
    _clouds(canvas, size, time);
    canvas
      ..save()
      ..translate(
        size.width * (layout.isWide ? .26 : .34),
        layout.top + 92 * unit,
      )
      ..scale(unit);
    paintPigeons(
      canvas,
      Color.lerp(
        const Color(0xFF6B5A48),
        const Color(0xFF9FB3BA),
        (now - 2).clamp(0, 1),
      )!,
      seconds,
    );
    canvas
      ..restore()
      ..save()
      ..translate(0, skyline + 8 * unit)
      ..scale(size.width / 400, unit)
      ..drawPath(_farCity, fill(_far.at(now)))
      ..drawPath(_city, fill(_near.at(now)));
    final lamps = ((now - 1.7) / .9).clamp(0.0, 1.0);
    if (lamps > 0) {
      canvas.drawPath(
        _windows,
        fill(const Color(0xFFFFD98A).withValues(alpha: .85 * lamps)),
      );
    }
    canvas.restore();

    final ink = LitInk(canvas, Light(now, _shade));
    _river(ink, size, time);
    onGround(canvas, time, .05, () {
      canvas
        ..scale(1.3)
        ..skew(.02 * sin(seconds * .9) - .05 * time.gust, 0);
      drawPalm(ink);
    });
    onGround(canvas, time, .94, () => paintLampPost(ink));
    _tram(ink, size, time);
    canvas.drawPath(groundOf(size, time), fill(_ground.at(now)));
    _pavement(canvas, size, time);
  }

  @override
  void paintFront(Canvas canvas, Size size, WorldTime time) {
    final ink = LitInk(canvas, Light(time.hour, _shade));
    onGround(canvas, time, .07, () => paintJars(ink));
    onGround(canvas, time, .195, () => paintCat(ink, time.seconds));
    onGround(
      canvas,
      time,
      .805,
      () => paintBasil(ink, time.seconds, time.gust),
    );
    onGround(canvas, time, .93, () => paintRadioTable(ink, time.seconds));
  }

  static Path _dome(double x, double base, double width) {
    final half = width / 2;
    return Path()
      ..moveTo(x - half, base)
      ..cubicTo(
        x - half * 1.16,
        base - half * .9, //
        x - half * .3,
        base - half * 1.2,
        x,
        base - half * 1.62,
      )
      ..cubicTo(
        x + half * .3,
        base - half * 1.2, //
        x + half * 1.16,
        base - half * .9,
        x + half,
        base,
      )
      ..close();
  }

  static Path _minaret(double x, double height) => union([
    box(x, -height / 2 + 20, 6.4, height + 40, 0),
    box(x, -height * .56, 11, 3, 0),
    box(x, -height * .82, 10, 3, 0),
    box(x, -height * .92, 4.4, height * .22, 0),
    lines([x - 3, -height, x, -height - 17, x + 3, -height], close: true),
  ]);

  static final _farCity = union([
    lines([
      -10, 60, -10, -10, 16, -10, 16, -18, 60, -18, 60, -8, 92, -8, 92, -20, //
      128,
      -20,
      128,
      -6,
      170,
      -6,
      170,
      -16,
      214,
      -16,
      214,
      -4,
      260,
      -4,
      260,
      -18,
      296,
      -18,
      296,
      -8,
      338,
      -8,
      338,
      -22,
      352,
      -22,
      352,
      -10,
      410,
      -10,
      410,
      60,
    ], close: true),
    _dome(110, -18, 26),
    _dome(236, -4, 30),
    _minaret(192, 58),
    // The tower of Cairo.
    lines([
      366, -8, 368.4, -96, 366, -100, 366, -108, 382, -108, 382, -100, //
      379.6, -96, 382, -8,
    ], close: true),
    box(374, -115, 9, 8, 0),
    box(374, -128, 1.6, 26, 0),
  ]);

  /// The mosque of Mohamed Ali, and houses below it.
  static final _city = union([
    lines([
      -10,
      60,
      -10,
      2,
      4,
      2,
      4,
      -16,
      62,
      -16,
      62,
      0,
      100,
      0,
      100,
      10,
      150,
      10, //
      150,
      -2,
      200,
      -2,
      200,
      8,
      262,
      8,
      262,
      -4,
      306,
      -4,
      306,
      8,
      344,
      8,
      344,
      -6,
      360, -6, 360, 4, 410, 4, 410, 60,
    ], close: true),
    box(33, -20, 34, 14, 0),
    _dome(33, -26, 31),
    _dome(12, -14, 14),
    _dome(54, -14, 14),
    _minaret(-1, 74),
    _minaret(66, 74),
    _dome(398, 4, 30),
  ]);

  static final _windows = () {
    final all = Path();
    for (final (x, y) in const [
      (14.0, -7.0), (24.0, -7.0), (42.0, -7.0), (52.0, -7.0), //
      (33.0, -19.0), (349.0, 1.0), (356.0, 1.0), (366.0, 12.0),
      (380.0, 12.0), (392.0, 12.0), (374.0, -104.0), (4.0, 10.0),
      (16.0, 12.0), (60.0, 10.0), (110.0, 16.0), (160.0, 6.0),
      (210.0, 14.0), (270.0, 6.0), (300.0, 4.0),
    ]) {
      all.addRect(Rect.fromCenter(center: Offset(x, y), width: 2.6, height: 4));
    }
    return all;
  }();

  void _sunAndMoon(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :seconds, :unit) = time;
    final center = Offset(size.width / 2, layout.skyline + 26 * unit);
    final reach = Size(
      min(size.width * (layout.isWide ? .37 : .41), 420 * unit),
      center.dy - layout.top - 64 * unit,
    );
    Offset on(double angle) =>
        center - Offset(cos(angle) * reach.width, sin(angle) * reach.height);

    final sun = pi * (.12 + now * .3 + max(0, now - 2) * .16);
    if (sin(sun) > -.25) {
      final at = on(sun);
      final shine = (1 - (now - 2).clamp(0.0, 1.0)) * .2;
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(seconds * .03)
        // Rays all over the sky, as on a poster.
        ..drawPath(
          _rays,
          Paint()
            ..shader = Gradient.radial(Offset.zero, 560 * unit, [
              const Color(0xFFFFF3CC).withValues(alpha: shine * 2),
              const Color(0xFFFFF3CC).withValues(alpha: 0),
            ]),
        )
        ..scale(unit)
        ..drawCircle(Offset.zero, 35, fill(const Color(0xFFFFE6A6)))
        ..drawCircle(
          Offset.zero,
          29,
          fill(
            Color.lerp(
              const Color(0xFFF3B23C),
              const Color(0xFFE0552F),
              (now < 1 ? 1 - now : now - 1).clamp(0, 1) * .8,
            )!,
          ),
        )
        ..restore();
    }
    final moon = pi * (-.36 + max(0, now - 2) * .7);
    if (sin(moon) < -.25) return;
    final at = on(moon);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(unit)
      ..drawCircle(
        Offset.zero,
        90,
        Paint()
          ..shader = Gradient.radial(Offset.zero, 90, const [
            Color(0x40FFF0C4),
            Color(0x00FFF0C4),
          ]),
      )
      ..rotate(-.5)
      ..drawPath(_crescent, fill(const Color(0xFFF7DD9A)))
      ..drawPath(_moonStar, fill(const Color(0xFFF7DD9A)))
      ..restore();
  }

  static final _crescent = crescent(27);
  static final _moonStar = star(5, 9, 3.8).shift(const Offset(17, -4));

  static final _rays = () {
    final rays = Path();
    for (var i = 0; i < 16; i++) {
      final way = i * pi / 8;
      rays.addPolygon([
        Offset.zero,
        Offset.fromDirection(way, 1400),
        Offset.fromDirection(way + pi / 16, 1400),
      ], true);
    }
    return rays;
  }();

  static final _cloud = union([
    box(0, 10, 118, 12, 6),
    oval(-22, 2, 48, 30),
    oval(14, -6, 56, 42),
    box(46, 18, 60, 8, 4),
  ]);

  void _clouds(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :seconds, :unit) = time;
    final paint = fill(_cloudTint.at(now));
    final span = size.width + 300 * unit;
    for (final (x, y, scale, speed) in const [
      (.2, .12, .8, 4.0),
      (.82, .22, 1.0, 3.2),
      (.5, .47, .66, 6.0),
    ]) {
      canvas
        ..save()
        ..translate(
          (x * size.width + seconds * speed) % span - 150 * unit,
          layout.top + y * (layout.skyline - layout.top),
        )
        ..scale(scale * unit)
        ..drawPath(_cloud, paint)
        ..restore();
    }
  }

  /// The Nile, with some light on it and boats.
  void _river(LitInk ink, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :seconds, :unit) = time;
    final top = layout.skyline + 28 * unit;
    final ripples = Path();
    for (var i = 0; i < 26; i++) {
      final own = (i * .618) % 1;
      final y = top + (7 + (i * 13) % 58) * unit;
      final x =
          (own * size.width + seconds * (3 + i % 4) * unit) %
              (size.width + 40 * unit) -
          20 * unit;
      final half = (5 + i % 3 * 4 + 2 * sin(seconds * 1.4 + i)) * unit;
      ripples
        ..moveTo(x - half, y)
        ..lineTo(x + half, y);
    }
    ink.canvas
      ..drawRect(
        Rect.fromLTRB(0, top, size.width, size.height),
        fill(_nile.at(now)),
      )
      ..drawPath(
        ripples,
        pen(_skyLow.at(now).withValues(alpha: .42), 1.8 * unit),
      );
    for (final (start, y, scale, speed) in const [
      (.02, 17.0, .72, 8.0),
      (.86, 27.0, .94, -11.0),
    ]) {
      final span = size.width + 90 * unit;
      final x =
          (start * size.width + seconds * speed * unit) % span - 45 * unit;
      ink.canvas
        ..save()
        ..translate(x, top + y * unit)
        ..scale(scale * unit * speed.sign, scale * unit);
      paintSailingBoat(ink, seconds + start * 9);
      ink.canvas.restore();
    }
  }

  /// It passes behind the pad every now and then.
  void _tram(LitInk ink, Size size, WorldTime time) {
    final WorldTime(:layout, :seconds, :unit) = time;
    final span = size.width + 560 * unit;
    final x =
        size.width + 60 * unit - (seconds * 62 * unit + size.width * .1) % span;
    if (x < -60 * unit) return;
    ink.canvas
      ..save()
      ..translate(x, layout.crest(x) - 26 * unit)
      ..rotate(atan2(layout.crest(x + 6) - layout.crest(x - 6), 12))
      ..scale(.96 * unit);
    paintTram(ink);
    ink.canvas.restore();
  }

  /// Tiles with the star of the tentmakers, worn by many feet.
  void _pavement(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, :unit) = time;
    final edge = Path();
    for (var x = -8.0; x <= size.width + 8; x += 8) {
      final y = layout.crest(x) + 7 * unit;
      x < 0 ? edge.moveTo(x, y) : edge.lineTo(x, y);
    }
    canvas
      ..save()
      ..clipPath(groundOf(size, time))
      ..translate(0, layout.wordsTop + 34 * unit)
      ..scale(unit);
    final columns = (size.width / unit / 46).ceil();
    for (var row = 0; row < 9; row++) {
      if (row * 46 * unit > size.height) break;
      for (var i = 0; i <= columns; i++) {
        canvas
          ..save()
          ..translate(i * 46.0 + (row.isOdd ? 23 : 0), row * 46.0)
          ..drawPath(_tile, pen(const Color(0x14FFF3D6), 1.6))
          ..restore();
      }
    }
    canvas
      ..restore()
      ..drawPath(edge, pen(const Color(0x66E3A733), 2 * unit));
  }

  static final _tile = Path()
    ..addPath(tentStar(13), Offset.zero)
    ..addPath(sided(4, 4), const Offset(23, 0));
}
