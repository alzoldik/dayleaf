import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/looks/art/lit_ink.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/workshop/road.dart';
import 'package:dayleaf/looks/workshop/shapes.dart';
import 'package:dayleaf/looks/world.dart';

const _skyTop = Hours(0xFF3B5573, 0xFF2F7197, 0xFFA8432A, 0xFF10161F);
const _skyLow = Hours(0xFFF6B47C, 0xFFD5E6DF, 0xFFFFC268, 0xFF3E566C);
const _cloudTint = Hours(0x73FFE0CB, 0xA6FFFFFF, 0x73FFD8A6, 0x1FA9BCD0);
const _far = Hours(0xFF8A8296, 0xFF7FA3B3, 0xFFA4583F, 0xFF2C3D52);
const _snow = Hours(0xFFFBE3CF, 0xFFFAFBF7, 0xFFFFD7A6, 0xFF8497AE);
const _mid = Hours(0xFF6E6264, 0xFF8C8C60, 0xFF7C4029, 0xFF1E2B39);
const _shade = Hours(0xFF4A4250, 0xFF30353A, 0xFF6B2C16, 0xFF101822);
const _asphalt = Hours(0xFF2A2E33, 0xFF30353A, 0xFF2E2A2B, 0xFF1A1F25);

/// A road under wide skies, and the garage beside it. The sun has teeth here.
class WorkshopWorld extends World {
  const WorkshopWorld();

  @override
  WorldColors get colors => const WorldColors(
    title: Color(0xFFF7F5EE),
    body: Color(0xFFC9D0D2),
    button: Color(0xFFF0701E),
    onButton: Color(0xFF1E2327),
    corner: Color(0xFFF7F5EE),
  );

  @override
  double get darkFrom => 0;

  @override
  void paintLand(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :unit) = time;
    paintSky(canvas, size, time, top: _skyTop, low: _skyLow);
    paintStars(canvas, size, time, ((now - 2.25) / .75).clamp(0, 1));
    _sunAndMoon(canvas, size, time);
    _clouds(canvas, size, time);
    _plane(canvas, size, time);
    canvas
      ..save()
      ..translate(0, layout.skyline)
      ..scale(size.width / 400, unit)
      ..drawPath(_range, fill(_far.at(now)))
      ..drawPath(_caps, fill(_snow.at(now)))
      ..translate(0, 34)
      ..drawPath(_mesas, fill(_mid.at(now)))
      ..restore();

    final ink = LitInk(canvas, Light(now, _shade));
    onGround(
      canvas,
      time,
      .072,
      () => paintWindPump(ink, time.seconds, time.gust),
    );
    onGround(canvas, time, .932, () => paintRoadSign(ink, time.seconds));
    _rider(ink, size, time);

    final road = groundOf(size, time);
    canvas.drawPath(road, fill(_asphalt.at(now)));
    _ground(canvas, size, time);
  }

  @override
  void paintFront(Canvas canvas, Size size, WorldTime time) {
    final ink = LitInk(canvas, Light(time.hour, _shade));
    onGround(canvas, time, .062, () => paintTyres(ink));
    onGround(canvas, time, .19, () => paintCone(ink));
    onGround(canvas, time, .815, () => paintCan(ink));
    onGround(canvas, time, .935, () => paintPump(ink, time.seconds));
  }

  static final _range = lines([
    -10, 10, 24, -52, 44, -26, 52, -34, 84, 14, 128, -12, 160, 16, //
    206, -26, 240, 8, 262, -4, 300, 24, 330, -10, 346, -2, 374, -60,
    396, -24, 410, -34, 410, 90, -10, 90,
  ], close: true);

  static final _caps = Path()
    ..addPath(
      lines([
        24, -52, 39.4, -32, 32, -35, 26, -25, 19, -35, 11.9, -30, //
      ], close: true),
      Offset.zero,
    )
    ..addPath(
      lines([
        374, -60, 387.4, -38, 380, -42, 375, -31, 369, -41, 362.4, -36, //
      ], close: true),
      Offset.zero,
    )
    ..addPath(
      lines([
        206, -26, 220, -12, 212, -15, 206, -8, 199, -15, 189.6, -11, //
      ], close: true),
      Offset.zero,
    );

  static final _mesas = lines([
    -10, -10, 32, -14, 44, 4, 92, 10, 150, 4, 160, -14, 230, -16, //
    244, 6, 300, 10, 340, 4, 354, -18, 410, -20, 410, 90, -10, 90,
  ], close: true);

  static final _gearSun = gearShape(37, teeth: 12);
  static final _nut = without(sided(6, 27), oval(0, 0, 25, 25));

  void _sunAndMoon(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :seconds, :unit) = time;
    final center = Offset(size.width / 2, layout.skyline + 26 * unit);
    final reach = Size(
      min(size.width * (layout.isWide ? .37 : .41), 420 * unit),
      center.dy - layout.top - 62 * unit,
    );
    void put(double angle, Color glow, void Function() draw) {
      if (sin(angle) < -.25) return;
      canvas
        ..save()
        ..translate(
          center.dx - cos(angle) * reach.width,
          center.dy - sin(angle) * reach.height,
        )
        ..scale(unit)
        ..drawCircle(
          Offset.zero,
          96,
          Paint()
            ..shader = Gradient.radial(
              Offset.zero,
              96,
              [glow, glow.withValues(alpha: 0)],
              const [.3, 1],
            ),
        );
      draw();
      canvas.restore();
    }

    put(
      pi * (.12 + now * .3 + max(0, now - 2) * .16),
      const Color(0x8CFFE7A8),
      () => canvas
        ..rotate(seconds * .16)
        ..drawPath(_gearSun, fill(const Color(0xFFFFC53A)))
        ..drawCircle(Offset.zero, 19, fill(const Color(0xFFF8A51B)))
        ..drawCircle(Offset.zero, 19, pen(const Color(0xFFFFE08A), 2.4))
        ..drawPath(_sunHoles, fill(const Color(0xFFFFE9AE))),
    );
    put(
      pi * (-.36 + max(0, now - 2) * .7),
      const Color(0x40DCE9F5),
      () => canvas
        ..rotate(.3 + seconds * .05)
        ..drawPath(
          _nut.shift(const Offset(1.6, 2)),
          fill(const Color(0xFF6F7F90)),
        )
        ..drawPath(_nut, fill(const Color(0xFFDCE4EA)))
        ..drawPath(oval(0, 0, 34, 34), pen(const Color(0xFFA9B7C4), 1.6)),
    );
  }

  static final _sunHoles = () {
    final holes = Path()
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: 4.4));
    for (var i = 0; i < 6; i++) {
      holes.addOval(
        Rect.fromCircle(
          center: Offset.fromDirection(i * pi / 3, 11.6),
          radius: 2.6,
        ),
      );
    }
    return holes;
  }();

  void _clouds(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :seconds, :unit) = time;
    final paint = fill(_cloudTint.at(now));
    final span = size.width + 320 * unit;
    for (final (x, y, scale, speed) in const [
      (.16, .2, 1.05, 5.0),
      (.66, .1, .76, 8.0),
      (.92, .36, 1.15, 4.0),
      (.42, .46, .66, 10.0),
    ]) {
      canvas
        ..save()
        ..translate(
          (x * size.width + seconds * speed) % span - 160 * unit,
          layout.top + y * (layout.skyline - layout.top),
        )
        ..scale(scale * unit)
        ..drawPath(_cloud, paint)
        ..restore();
    }
  }

  static final _cloud = union([
    box(0, 8, 128, 15, 7.5),
    box(-18, -4, 66, 17, 8.5),
    box(14, -14, 42, 15, 7.5),
    box(40, 20, 74, 11, 5.5),
  ]);

  /// A small one that comes by now and then.
  void _plane(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :seconds, :unit) = time;
    final span = size.width + 260 * unit;
    final x = span - (seconds * 34 * unit + size.width * .4) % span - 90 * unit;
    canvas
      ..save()
      ..translate(x, layout.top + (76 + 7 * sin(seconds * 1.1)) * unit)
      ..scale(unit)
      ..rotate(.05 * cos(seconds * 1.1));
    paintSmallPlane(LitInk(canvas, Light(now, _shade)), seconds);
    canvas.restore();
  }

  /// Somebody drives by behind the pad.
  void _rider(LitInk ink, Size size, WorldTime time) {
    final WorldTime(:layout, :seconds, :unit) = time;
    final span = size.width + 620 * unit;
    final x = (seconds * 108 * unit + size.width * .02) % span - 60 * unit;
    if (x > size.width + 60 * unit) return;
    final y = layout.crest(x) + 2 * unit;
    ink.canvas
      ..save()
      ..translate(x, y)
      ..rotate(atan2(layout.crest(x + 6) - layout.crest(x - 6), 12))
      ..scale(unit);
    paintRider(ink, seconds);
    ink.canvas.restore();
  }

  /// Its edge, gravel, and where somebody took off in a hurry.
  void _ground(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, :unit) = time;
    final edge = Path();
    for (var x = -8.0; x <= size.width + 8; x += 8) {
      final y = layout.crest(x) + 7 * unit;
      x < 0 ? edge.moveTo(x, y) : edge.lineTo(x, y);
    }
    final gravel = Path();
    final random = Random(8);
    for (var i = 0; i < 70; i++) {
      final x = random.nextDouble() * size.width;
      final top = layout.crest(x) + 20 * unit;
      final y = top + random.nextDouble() * (size.height - top);
      if (top > size.height) continue;
      gravel.addPath(
        lines([-2.4, 0, 0, -1.8, 2.6, -.4, 1, 1.6], close: true),
        Offset(x, y),
      );
    }
    canvas
      ..drawPath(edge, pen(const Color(0x52F7F5EE), 1.8 * unit))
      ..drawPath(gravel, fill(const Color(0x1AF7F5EE)))
      ..save()
      ..translate(size.width * (layout.isWide ? .62 : .06), size.height)
      ..scale(unit)
      ..drawPath(_tracks, fill(const Color(0x47101418)))
      ..restore();
  }

  static final _tracks = () {
    final tracks = Path();
    for (final shift in [0.0, 44.0]) {
      for (var i = 0; i < 30; i++) {
        final t = i / 30;
        final at = Offset(shift + 250 * t * t, 10 - 210 * t);
        tracks.addPath(
          moved(
            lines([
              -8, 2, 0, -2, 8, 2, 8, -1, 0, -5, -8, -1, //
            ], close: true),
            at,
            angle: atan2(500 * t, 210),
          ),
          Offset.zero,
        );
      }
    }
    return tracks;
  }();
}
