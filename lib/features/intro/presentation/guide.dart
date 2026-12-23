import 'dart:math';

import 'package:flutter/widgets.dart';

import 'package:dayleaf/looks/look_kit.dart';

typedef Perch = ({Offset at, double size});

/// Who shows the calendar around: the leaf from the cover, or whoever the
/// calendar has. It sits, or is on its way from one place to another in a loop
/// with dots behind it.
class GuidePainter extends CustomPainter {
  GuidePainter({
    required this.kit,
    required this.before,
    required this.swap,
    required this.from,
    required this.to,
    required this.flight,
    required this.clock,
    required this.shift,
    required this.unit,
    required super.repaint,
  });

  final LookKit kit;

  /// Whose guide it was until now. It turns into the new one while [swap] runs.
  final LookKit before;
  final Animation<double> swap;
  final Perch from;
  final Perch to;
  final Animation<double> flight;
  final ValueNotifier<double> clock;

  /// Moves it along with what it holds on to.
  final Offset Function() shift;
  final double unit;

  Offset _at(double t) {
    final way = Curves.easeInOutCubic.transform(t);
    return Offset.lerp(from.at, to.at, way)! +
        Offset(64 * sin(2 * pi * t), -96 * sin(pi * t)) * unit;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = flight.value;
    if (t > 0 && t < 1) {
      for (var i = 1; i <= 11; i++) {
        final back = t - i * .034 - .03;
        if (back <= 0) break;
        canvas.drawCircle(
          _at(back),
          (3 - i * .16) * unit,
          Paint()
            ..color = const Color(0xFFFFF6E2)
                .withValues(alpha: .95 * (1 - i / 12) * sin(pi * t)),
        );
      }
    }
    final now = clock.value;
    final at = _at(t) + shift() + Offset(0, 2.6 * sin(now * 2.2)) * unit;
    final width =
        from.size +
        (to.size - from.size) * Curves.easeOut.transform(min(t * 1.6, 1));
    final flying = sin(pi * t);
    final turn = before == kit ? -1.0 : cos(pi * swap.value);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(.05 * sin(now * 1.7) + .55 * sin(2 * pi * t))
      // Turning makes it narrow for a moment.
      ..scale(turn.abs() * (1 - .3 * flying * sin(now * 15).abs()), 1);
    (turn > 0 ? before : kit).paintGuide(
      canvas,
      width,
      seconds: now,
      flying: flying,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(GuidePainter old) =>
      old.from != from ||
      old.to != to ||
      old.kit != kit ||
      old.before != before;
}
