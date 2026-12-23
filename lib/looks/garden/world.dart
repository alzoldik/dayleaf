import 'dart:math';

import 'package:flutter/material.dart';

import 'package:dayleaf/features/intro/logic/intro_layout.dart';
import 'package:dayleaf/looks/garden/icons.dart';
import 'package:dayleaf/looks/garden/plants.dart';
import 'package:dayleaf/looks/world.dart';
import 'package:dayleaf/shared/cute_icon.dart';

const _skyTop = Hours(0xFFF3AFAE, 0xFF7CC0E6, 0xFFF08F5B, 0xFF1C2B50);
const _skyLow = Hours(0xFFFDEBCB, 0xFFE6F6EC, 0xFFFCE3A6, 0xFF8574A6);
const _farHill = Hours(0xFFD3CBA9, 0xFFB5DBA5, 0xFFDDBC72, 0xFF47598A);
const _midHill = Hours(0xFF9DBE94, 0xFF86C27C, 0xFFABA754, 0xFF31467A);
const _nearHill = Hours(0xFF336450, 0xFF2F6B4C, 0xFF3A6040, 0xFF173A3E);
const _light = Hours(0xFFFFEFE4, 0xFFFFFFFF, 0xFFFFE6BD, 0xFF8C9CCB);

/// Hills with flowers, which change their colours with the sky.
class GardenWorld extends World {
  const GardenWorld();

  @override
  WorldColors get colors => const WorldColors(
    title: Color(0xFFFBFCF9),
    body: Color(0xFFE3EBDD),
    button: Color(0xFFFBFCF9),
    onButton: Color(0xFF1D2A24),
    corner: Color(0xFF1D2A24),
  );

  @override
  void paintLand(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :unit) = time;
    final skyline = layout.skyline;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, .72],
          colors: [_skyTop.at(now), _skyLow.at(now)],
        ).createShader(Offset.zero & size),
    );
    _stars(canvas, size, time);
    _sunAndMoon(canvas, size, time);
    _clouds(canvas, size, time);
    _hill(
      canvas,
      size,
      _farHill.at(now),
      skyline - 24 * unit,
      30 * unit,
      1.5,
      .4,
    );
    _birds(canvas, size, time);
    _hill(
      canvas,
      size,
      _midHill.at(now),
      skyline + 22 * unit,
      24 * unit,
      1.9,
      2.6,
    );

    paintPlants(canvas, time, behindPad: true, light: _light.at(now));
    final near = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width + 8; x += 8) {
      near.lineTo(x, layout.crest(x));
    }
    near
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(near, Paint()..color = _nearHill.at(now));
    _turf(canvas, size, layout);
  }

  @override
  void paintFront(Canvas canvas, Size size, WorldTime time) =>
      paintPlants(canvas, time, behindPad: false, light: _light.at(time.hour));

  /// Small marks that keep the hill from being one flat colour.
  void _turf(Canvas canvas, Size size, IntroLayout layout) {
    final pen = Paint()
      ..color = const Color(0x1FE8F5DC)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * layout.unit
      ..strokeCap = StrokeCap.round;
    final random = Random(8);
    final blade = 6 * layout.unit;
    for (var i = 0; i < 44; i++) {
      final x = random.nextDouble() * size.width;
      final top = layout.crest(x) + 22 * layout.unit;
      if (top > size.height) continue;
      final y = top + random.nextDouble() * (size.height - top);
      canvas.drawPath(
        Path()
          ..moveTo(x - blade, y - blade)
          ..quadraticBezierTo(x - blade * .3, y - blade * .5, x, y)
          ..quadraticBezierTo(x, y - blade, x + blade * .2, y - blade * 1.5)
          ..moveTo(x, y)
          ..quadraticBezierTo(
            x + blade * .4,
            y - blade * .5,
            x + blade * 1.1,
            y - blade * .9,
          ),
        pen,
      );
    }
  }

  void _hill(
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
      path.lineTo(x, y - (sin(t) + .35 * sin(t * 2.3 + 1)) * height);
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _sunAndMoon(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :seconds) = time;
    final center = Offset(size.width / 2, layout.skyline + 26 * layout.unit);
    final reach = Size(
      min(size.width * (layout.isWide ? .37 : .41), 420 * layout.unit),
      center.dy - layout.top - 56 * layout.unit,
    );
    Offset on(double angle) =>
        center - Offset(cos(angle) * reach.width, sin(angle) * reach.height);

    void put(CuteIcon icon, double angle, double width, Color glow) {
      if (sin(angle) < -.25) return;
      final at = on(angle);
      canvas.drawCircle(
        at,
        width * .95,
        Paint()
          ..shader = RadialGradient(colors: [glow, glow.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: at, radius: width * .95)),
      );
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(.05 * sin(seconds * .9));
      icon.paint(canvas, width, gardenIcons);
      canvas.restore();
    }

    put(
      CuteIcon.sun,
      pi * (.12 + now * .3 + max(0, now - 2) * .16),
      84 * layout.unit,
      const Color(0x8CFFF3C4),
    );
    put(
      CuteIcon.moon,
      pi * (-.36 + max(0, now - 2) * .7),
      66 * layout.unit,
      const Color(0x59FFF0B8),
    );
  }

  void _stars(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :seconds) = time;
    final shown = ((now - 2.25) / .75).clamp(0.0, 1.0);
    if (shown == 0) return;
    final random = Random(5);
    for (var i = 0; i < 46; i++) {
      final at = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * layout.wordsTop * .8,
      );
      final own = random.nextDouble();
      final shine = .55 + .45 * sin(seconds * (1 + own * 2) + own * 20);
      canvas.drawCircle(
        at,
        (.8 + own * 1.5) * layout.unit,
        Paint()
          ..color = const Color(0xFFFFF4CF)
              .withValues(alpha: shown * shine * .9),
      );
    }
  }

  void _clouds(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :seconds) = time;
    final night = (now - 2).clamp(0.0, 1.0);
    final paint = Paint()
      ..color = Color.lerp(
        const Color(0xBFFFFFFF),
        const Color(0x40C9BEE6),
        night,
      )!;
    const clouds = [
      (.08, .15, 1.15, 5.0),
      (.62, .1, .8, 7.5),
      (.9, .27, 1.0, 4.0),
      (.36, .34, .62, 9.0),
    ];
    final span = size.width + 260 * layout.unit;
    for (final (x, y, scale, speed) in clouds) {
      final at = (x * size.width + seconds * speed) % span;
      canvas
        ..save()
        ..translate(
          at - 130 * layout.unit,
          layout.top + y * (layout.wordsTop - layout.top),
        )
        ..scale(scale * layout.unit)
        ..drawPath(_cloud, paint)
        ..restore();
    }
  }

  static final _cloud = Path()
    ..addRRect(RRect.fromLTRBR(-62, -2, 66, 26, const Radius.circular(14)))
    ..addOval(Rect.fromCircle(center: const Offset(-24, -2), radius: 23))
    ..addOval(Rect.fromCircle(center: const Offset(16, -12), radius: 30));

  /// Two birds by day, fireflies by night.
  void _birds(Canvas canvas, Size size, WorldTime time) {
    final WorldTime(:layout, hour: now, :seconds) = time;
    final day = (2.5 - now).clamp(0.0, 1.0);
    final pen = Paint()
      ..color = const Color(0xFF2A3A32).withValues(alpha: .7 * day)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2 * layout.unit
      ..strokeCap = StrokeCap.round;
    for (final (start, y, speed) in const [(.1, .2, 21.0), (.2, .25, 21.0)]) {
      final x = (start * size.width + seconds * speed) % (size.width + 80) - 40;
      final wing = sin(seconds * 7 + start * 30) * 4;
      final at = Offset(x, layout.top + y * layout.skyline);
      final wide = 9 * layout.unit;
      canvas.drawPath(
        Path()
          ..moveTo(at.dx - wide, at.dy - 3 - wing)
          ..quadraticBezierTo(at.dx - wide * .4, at.dy - 5 - wing, at.dx, at.dy)
          ..quadraticBezierTo(
            at.dx + wide * .4,
            at.dy - 5 - wing,
            at.dx + wide,
            at.dy - 3 - wing,
          ),
        pen,
      );
    }
    final night = ((now - 2.4) / .6).clamp(0.0, 1.0);
    if (night == 0) return;
    for (var i = 0; i < 12; i++) {
      final own = i * 1.7;
      final at = Offset(
        size.width * ((i * .37 + .06) % 1) + 16 * sin(seconds * .7 + own),
        layout.wordsTop -
            (20 + (i * 31) % 90) * layout.unit +
            12 * cos(seconds * .9 + own),
      );
      final glow = night * (.5 + .5 * sin(seconds * 2 + own * 3));
      canvas
        ..drawCircle(
          at,
          8 * layout.unit,
          Paint()
            ..color = const Color(0xFFFFE27A).withValues(alpha: .22 * glow),
        )
        ..drawCircle(
          at,
          2.2 * layout.unit,
          Paint()..color = const Color(0xFFFFF2B8).withValues(alpha: glow),
        );
    }
  }
}
