import 'dart:math';

import 'package:flutter/widgets.dart';

import 'package:dayleaf/shared/cute_icon.dart';

typedef Perch = ({Offset at, double size});

/// The leaf from the cover, sitting, or on its way from one place to another in
/// a loop with dots behind it.
class LeafFlightPainter extends CustomPainter {
  LeafFlightPainter({
    required this.from,
    required this.to,
    required this.flight,
    required this.clock,
    required this.shift,
    required this.unit,
    required super.repaint,
  });

  final Perch from;
  final Perch to;
  final Animation<double> flight;
  final ValueNotifier<double> clock;

  /// Moves the leaf along with what it holds on to.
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
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..rotate(.05 * sin(now * 1.7) + .55 * sin(2 * pi * t))
      // Turning in the air makes it narrow for a moment.
      ..scale(1 - .3 * flying * sin(now * 15).abs(), 1);
    CuteIcon.leaf.paint(canvas, width);
    canvas.restore();
  }

  @override
  bool shouldRepaint(LeafFlightPainter old) => old.from != from || old.to != to;
}
