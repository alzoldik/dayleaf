import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/dracula/castle.dart';
import 'package:dayleaf/looks/dracula/shapes.dart';
import 'package:dayleaf/looks/world.dart';

// It is never day here: dusk, night, a red midnight and the hour before dawn.
const _skyTop = Hours(0xFF2C1D3F, 0xFF191631, 0xFF2B0F22, 0xFF11142C);
const _skyLow = Hours(0xFFC0475A, 0xFF52468C, 0xFFA82C41, 0xFF5B6FA8);
const _far = Hours(0xFF5D3358, 0xFF3A3268, 0xFF5A1F3A, 0xFF33406F);
const _mid = Hours(0xFF3D2445, 0xFF272250, 0xFF3C152C, 0xFF222B53);
const _near = Hours(0xFF1D1428, 0xFF16122A, 0xFF1D0E1D, 0xFF121730);
const _fog = Hours(0xFFE58E8C, 0xFF9A8CCB, 0xFFD9606E, 0xFFA9BCEA);
const _moonTint = Hours(0xFFFFC98F, 0xFFFFF0CE, 0xFFFF9A84, 0xFFF3F1FF);
const _window = Color(0xFFFFCB57);

/// The castle on its hill, a graveyard and fog.
class DraculaWorld extends World {
  const DraculaWorld();

  @override
  WorldColors get colors => const WorldColors(
    title: Color(0xFFF7EDD9),
    body: Color(0xFFD5CBE3),
    button: Color(0xFFC22A41),
    onButton: Color(0xFFFFF6EA),
    corner: Color(0xFFF7EDD9),
  );

  @override
  double get darkFrom => 0;

  @override
  void paintLand(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :unit) = time;
    final skyline = layout.skyline;
    paintSky(canvas, size, time, top: _skyTop, low: _skyLow);
    paintStars(canvas, size, time, min(1, .35 + now * .4));
    _moon(canvas, size, time);
    _clouds(canvas, size, time);
    _ridge(canvas, size, _far.at(now), skyline - 34 * unit, 34 * unit, 2.1, .3);
    _paintCastle(canvas, size, time);
    _ridge(canvas, size, _mid.at(now), skyline + 26 * unit, 20 * unit, 1.4, 2);
    _bats(canvas, size, time);
    final ground = _near.at(now);
    for (final (x, height, turned) in const [
      (.07, 2.6, false),
      (.19, 1.7, true),
      (.83, 1.8, false),
      (.95, 2.7, true),
    ]) {
      onGround(canvas, time, x, () {
        canvas.scale(turned ? -1 : 1, 1);
        paintBareTree(canvas, height, ground);
      });
    }
    _drift(canvas, size, time, 20, .16);
    _paintGround(canvas, size, time, ground);
  }

  @override
  void paintFront(Canvas canvas, Size size, WorldTime time) {
    final now = time.hour;
    final stone = Color.lerp(_far.at(now), const Color(0xFFB7ABD2), .42)!;
    final shade = Color.lerp(stone, _near.at(now), .46)!;
    for (final (i, (x, scale, lean)) in const [
      (.05, .95, -.09),
      (.2, .72, .07),
      (.8, .74, -.06),
      (.93, 1.0, .1),
    ].indexed) {
      onGround(canvas, time, x, () {
        canvas
          ..rotate(lean)
          ..scale(scale);
        _grave(canvas, i, stone, shade);
      });
    }
    // Blades that move with the wind.
    final blades = Path();
    final width = time.layout.isWide ? size.width * .5 : size.width;
    for (var i = 0; i < 34; i++) {
      final x = width * ((i * .618) % 1);
      if (x > width * .3 && x < width * .7) continue;
      final y = time.layout.crest(x) + 6 * time.unit;
      final high = (13 + i * 7 % 11) * time.unit;
      final lean =
          high * (.12 * sin(time.seconds * 1.4 + i) + .7 * time.gust + .1);
      blades
        ..moveTo(x - 2.2 * time.unit, y)
        ..quadraticBezierTo(x, y - high * .5, x + lean, y - high)
        ..quadraticBezierTo(
          x + 2 * time.unit,
          y - high * .4,
          x + 2.2 * time.unit,
          y,
        )
        ..close();
    }
    canvas.drawPath(blades, fill(Color.lerp(_near.at(now), _far.at(now), .4)!));
    _drift(canvas, size, time, -2, .2);
  }

  void _paintGround(Canvas canvas, Size size, WorldTime time, Color color) {
    final layout = time.layout;
    canvas.drawPath(groundOf(size, time), fill(color));
    // Flagstones that show here and there.
    final stones = Path();
    final random = Random(8);
    for (var i = 0; i < 26; i++) {
      final x = random.nextDouble() * size.width;
      final top = layout.crest(x) + 24 * layout.unit;
      final y = top + random.nextDouble() * (size.height - top);
      if (top > size.height) continue;
      stones.addOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: (12 + random.nextDouble() * 22) * layout.unit,
          height: (4 + random.nextDouble() * 4) * layout.unit,
        ),
      );
    }
    canvas.drawPath(stones, fill(const Color(0x0DE8DCFF)));
  }

  /// It crosses the sky as the sun does elsewhere.
  void _moon(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :unit) = time;
    final low = layout.skyline - 10 * unit;
    final high = layout.top + 74 * unit;
    final way = now / 3;
    final at = Offset(
      size.width * (layout.isWide ? .1 + .3 * way : .16 + .66 * way),
      lerpDouble(low, high, sin(pi * (.17 + way * .55)))!,
    );
    final radius = 46 * unit;
    final tint = _moonTint.at(now);
    canvas
      ..drawCircle(
        at,
        radius * 3.4,
        Paint()
          ..shader = Gradient.radial(
            at,
            radius * 3.4,
            [tint.withValues(alpha: .5), tint.withValues(alpha: 0)],
            const [.24, 1],
          ),
      )
      ..drawCircle(at, radius, fill(tint))
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(radius / 36)
      ..drawPath(_craters, fill(const Color(0x26704A30)))
      ..restore();
  }

  static final _craters = Path()
    ..addOval(Rect.fromCircle(center: const Offset(-14, 6), radius: 8))
    ..addOval(Rect.fromCircle(center: const Offset(10, 16), radius: 6))
    ..addOval(Rect.fromCircle(center: const Offset(14, -10), radius: 8.6))
    ..addOval(Rect.fromCircle(center: const Offset(-8, -17), radius: 4.6))
    ..addOval(Rect.fromCircle(center: const Offset(-2, 1), radius: 3));

  /// Thin dark ones that pass in front of the moon.
  void _clouds(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :seconds, :unit) = time;
    final paint = fill(_far.at(now).withValues(alpha: .62));
    final span = size.width + 320 * unit;
    for (final (x, y, scale, speed) in const [
      (.1, .3, 1.2, 6.0),
      (.55, .18, .9, 9.0),
      (.85, .46, 1.35, 4.6),
      (.3, .56, .8, 11.0),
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
    box(0, 6, 150, 13, 6.5),
    box(-26, -2, 78, 14, 7),
    box(30, 13, 84, 10, 5),
    oval(6, -4, 44, 22),
  ]);

  void _ridge(
    Canvas canvas,
    Size size,
    Color color,
    double y,
    double height,
    double waves,
    double shift,
  ) {
    final path = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width + 10; x += 10) {
      final t = x / size.width * pi * waves + shift;
      // Sharp tops: a hill of the other world folded upwards.
      final fold = 1 - sin(t).abs() + .3 * (1 - sin(t * 2.7 + 1).abs());
      path.lineTo(x, y - fold * height);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, fill(color));
  }

  /// Far away, as a shape with a light in some of its windows.
  void _paintCastle(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :unit, :seconds) = time;
    final wall = Color.lerp(_far.at(now), _mid.at(now), .55)!;
    canvas
      ..save()
      ..translate(
        size.width * (layout.isWide ? .44 : .82),
        layout.skyline - 22 * unit,
      )
      ..scale(1.05 * unit)
      ..drawPath(_castle, fill(wall))
      ..drawPath(
        _castleWindows,
        fill(_window.withValues(alpha: .8 + .2 * sin(seconds * 3.1))),
      )
      ..restore();
  }

  static final Path _castle = () {
    Path tower(double x, double width, double top, double cone) => union([
      box(x, top / 2 + 10, width, -top + 20, 0),
      box(x, top, width + 5, 5, 0),
      lines([
        x - width / 2 - 4,
        top - 2,
        x,
        top - cone,
        x + width / 2 + 4,
        top - 2, //
      ], close: true),
    ]);
    return union([
      tower(-34, 14, -46, 26),
      tower(-6, 17, -86, 36),
      tower(24, 13, -58, 28),
      box(-4, -16, 66, 56, 0),
      for (var x = -34.0; x < 28; x += 9) box(x + 2, -46, 4.6, 6, 0),
      lines([-60, 30, -40, 2, 30, 0, 56, 30], close: true),
    ]);
  }();

  static final Path _castleWindows = () {
    final all = Path();
    for (final (x, y) in const [
      (-34.0, -34.0), (-6.0, -74.0), (-6.0, -58.0), (24.0, -46.0), //
      (-20.0, -26.0), (8.0, -26.0), (-6.0, -14.0),
    ]) {
      all.addRRect(
        RRect.fromLTRBAndCorners(
          x - 2,
          y - 4,
          x + 2,
          y + 4,
          topLeft: const Radius.circular(2),
          topRight: const Radius.circular(2),
        ),
      );
    }
    return all;
  }();

  void _bats(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, :seconds, :unit) = time;
    final paint = fill(const Color(0xFF120D1B));
    for (final (start, y, speed, scale) in const [
      (.1, .3, 26.0, .72),
      (.24, .37, 27.0, .5),
      (.62, .22, -21.0, .6),
      (.5, .5, 33.0, .42),
      (.9, .42, -25.0, .46),
    ]) {
      final span = size.width + 90;
      final x = (start * size.width + seconds * speed) % span - 45;
      final wing = sin(seconds * 11 + start * 40);
      canvas
        ..save()
        ..translate(
          x,
          layout.top +
              y * layout.skyline +
              9 * unit * sin(seconds * 1.6 + start * 20),
        )
        ..rotate(.14 * sin(seconds * 1.3 + start * 9))
        // Seen from the side, a wing that goes down is a wing that is shorter.
        ..scale(scale * unit, scale * unit * (.66 + .46 * wing))
        ..drawPath(batShape, paint)
        ..restore();
    }
  }

  /// Fog along the ground. Gradients cost less than a blur.
  void _drift(
    Canvas canvas,
    Size size,
    WorldTime time,
    double above,
    double alpha,
  ) {
    final WorldTime(:layout, hour: now, :seconds, :unit) = time;
    final color = _fog.at(now);
    final width = layout.isWide ? size.width * .55 : size.width;
    for (var i = 0; i < 4; i++) {
      final wide = (150 + i * 24) * unit;
      final x =
          (i * .31 * width + seconds * (7 + i * 3)) % (width + wide * 2) - wide;
      final near = x.clamp(0.0, width);
      final center = Offset(x, layout.crest(near) - above * unit);
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..scale(1, .2)
        ..drawCircle(
          Offset.zero,
          wide,
          Paint()
            ..shader = Gradient.radial(Offset.zero, wide, [
              color.withValues(alpha: alpha),
              color.withValues(alpha: 0),
            ]),
        )
        ..restore();
    }
  }

  void _grave(Canvas canvas, int kind, Color stone, Color shade) {
    final slab = _slabs[kind % _slabs.length];
    canvas
      ..drawPath(slab.shift(const Offset(3.4, 0)), fill(shade))
      ..drawPath(slab, fill(stone))
      ..drawPath(_signs[kind % _signs.length], fill(shade));
  }

  static final _slabs = [
    Path()
      ..moveTo(-17, 6)
      ..lineTo(-17, -32)
      ..cubicTo(-17, -56, 17, -56, 17, -32)
      ..lineTo(17, 6)
      ..close(),
    union([box(0, -20, 8, 56, 1), box(0, -32, 28, 8, 1)]),
    lines([-15, 6, -15, -36, 0, -46, 15, -36, 15, 6], close: true),
  ];

  static final _signs = [
    union([
      moved(batShape, const Offset(0, -31), scale: .56),
      box(0, -18, 18, 2, 1),
      box(0, -12, 12, 2, 1),
    ]),
    Path(),
    union([box(0, -24, 3, 18, 1), box(0, -28, 11, 3, 1)]),
  ];
}
