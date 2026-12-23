import 'dart:math';

import 'package:flutter/material.dart';

import 'package:dayleaf/features/intro/logic/intro_layout.dart';
import 'package:dayleaf/features/intro/presentation/plants.dart';
import 'package:dayleaf/shared/cute_icon.dart';

/// One colour for each hour of the introduction: dawn, noon, late sun, night.
class _Hours {
  const _Hours(this.dawn, this.noon, this.late, this.night);

  final int dawn, noon, late, night;

  Color at(double hour) {
    final all = [dawn, noon, late, night];
    final from = hour.floor().clamp(0, 2);
    return Color.lerp(
      Color(all[from]),
      Color(all[from + 1]),
      (hour - from).clamp(0.0, 1.0),
    )!;
  }
}

const _skyTop = _Hours(0xFFF3AFAE, 0xFF7CC0E6, 0xFFF08F5B, 0xFF1C2B50);
const _skyLow = _Hours(0xFFFDEBCB, 0xFFE6F6EC, 0xFFFCE3A6, 0xFF8574A6);
const _farHill = _Hours(0xFFD3CBA9, 0xFFB5DBA5, 0xFFDDBC72, 0xFF47598A);
const _midHill = _Hours(0xFF9DBE94, 0xFF86C27C, 0xFFABA754, 0xFF31467A);
const _nearHill = _Hours(0xFF336450, 0xFF2F6B4C, 0xFF3A6040, 0xFF173A3E);
const _light = _Hours(0xFFFFEFE4, 0xFFFFFFFF, 0xFFFFE6BD, 0xFF8C9CCB);

/// The sky, the hills and everything that grows behind the pad.
class WorldPainter extends CustomPainter {
  WorldPainter({
    required this.layout,
    required this.hour,
    required this.clock,
    required this.gust,
  }) : super(repaint: Listenable.merge([hour, clock, gust]));

  final IntroLayout layout;

  /// 0 at dawn to 3 at night.
  final Animation<double> hour;

  /// Seconds since the start.
  final ValueNotifier<double> clock;

  /// Wind, which bends the plants, from 0 to 1.
  final Animation<double> gust;

  @override
  void paint(Canvas canvas, Size size) {
    final now = hour.value;
    final unit = layout.unit;
    final skyline = layout.skyline;
    layout.mirror(canvas);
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
    _stars(canvas, size, now);
    _sunAndMoon(canvas, size, now, skyline);
    _clouds(canvas, size, now);
    _hill(canvas, size, _farHill.at(now), skyline - 24 * unit, 30, 1.5, .4);
    _birds(canvas, size, now, skyline);
    _hill(canvas, size, _midHill.at(now), skyline + 22 * unit, 24, 1.9, 2.6);

    paintPlants(
      canvas,
      layout,
      behindPad: true,
      seconds: clock.value,
      gust: gust.value,
      light: _light.at(now),
    );
    final near = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width + 8; x += 8) {
      near.lineTo(x, layout.crest(x));
    }
    near
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(near, Paint()..color = _nearHill.at(now));
    _turf(canvas, size);
  }

  /// Small marks that keep the hill from being one flat colour.
  void _turf(Canvas canvas, Size size) {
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
      path.lineTo(
        x,
        y - (sin(t) + .35 * sin(t * 2.3 + 1)) * height * layout.unit,
      );
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _sunAndMoon(Canvas canvas, Size size, double now, double skyline) {
    final center = Offset(size.width / 2, skyline + 26 * layout.unit);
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
        ..rotate(.05 * sin(clock.value * .9));
      icon.paint(canvas, width);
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

  void _stars(Canvas canvas, Size size, double now) {
    final shown = ((now - 2.25) / .75).clamp(0.0, 1.0);
    if (shown == 0) return;
    final random = Random(5);
    for (var i = 0; i < 46; i++) {
      final at = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * layout.wordsTop * .8,
      );
      final own = random.nextDouble();
      final shine = .55 + .45 * sin(clock.value * (1 + own * 2) + own * 20);
      canvas.drawCircle(
        at,
        (.8 + own * 1.5) * layout.unit,
        Paint()
          ..color = const Color(0xFFFFF4CF)
              .withValues(alpha: shown * shine * .9),
      );
    }
  }

  void _clouds(Canvas canvas, Size size, double now) {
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
      final at = (x * size.width + clock.value * speed) % span;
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
  void _birds(Canvas canvas, Size size, double now, double skyline) {
    final day = (2.5 - now).clamp(0.0, 1.0);
    final pen = Paint()
      ..color = const Color(0xFF2A3A32).withValues(alpha: .7 * day)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2 * layout.unit
      ..strokeCap = StrokeCap.round;
    for (final (start, y, speed) in const [(.1, .2, 21.0), (.2, .25, 21.0)]) {
      final x =
          (start * size.width + clock.value * speed) % (size.width + 80) - 40;
      final wing = sin(clock.value * 7 + start * 30) * 4;
      final at = Offset(x, layout.top + y * skyline);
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
        size.width * ((i * .37 + .06) % 1) + 16 * sin(clock.value * .7 + own),
        layout.wordsTop -
            (20 + (i * 31) % 90) * layout.unit +
            12 * cos(clock.value * .9 + own),
      );
      final glow = night * (.5 + .5 * sin(clock.value * 2 + own * 3));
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

  @override
  bool shouldRepaint(WorldPainter old) =>
      old.layout.size != layout.size ||
      old.layout.fromRight != layout.fromRight;
}

/// What grows in front of the pad.
class MeadowPainter extends CustomPainter {
  MeadowPainter({
    required this.layout,
    required this.hour,
    required this.clock,
    required this.gust,
  }) : super(repaint: Listenable.merge([hour, clock, gust]));

  final IntroLayout layout;
  final Animation<double> hour;
  final ValueNotifier<double> clock;
  final Animation<double> gust;

  @override
  void paint(Canvas canvas, Size size) {
    layout.mirror(canvas);
    paintPlants(
      canvas,
      layout,
      behindPad: false,
      seconds: clock.value,
      gust: gust.value,
      light: _light.at(hour.value),
    );
  }

  @override
  bool shouldRepaint(MeadowPainter old) =>
      old.layout.size != layout.size ||
      old.layout.fromRight != layout.fromRight;
}
