import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/looks/look_kit.dart';

/// A page of a notebook with rings along its upper edge.
class RingNote extends StatelessWidget {
  const RingNote({super.key, required this.child});

  /// The room the rings take above what is written.
  static const ringHeight = 44.0;

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _RingPainter(context.kit.note),
    child: Padding(
      padding: const EdgeInsets.only(top: ringHeight),
      child: child,
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.note);

  final NoteKit note;

  static const _edge = 15.0;

  @override
  void paint(Canvas canvas, Size size) {
    RRect page(double inset, double top) => RRect.fromLTRBAndCorners(
      inset,
      top,
      size.width - inset,
      size.height + 40,
      topLeft: const Radius.circular(16),
      topRight: const Radius.circular(16),
    );
    canvas
      ..drawRRect(page(9, _edge - 6), Paint()..color = note.below.$1)
      ..drawRRect(page(4, _edge - 3), Paint()..color = note.below.$2)
      ..drawRRect(page(0, _edge), Paint()..color = note.paper);

    final count = (size.width / 34).floor();
    final gap = size.width / count;
    for (var i = 0; i < count; i++) {
      final x = gap * (i + .5);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, _edge + 13), width: 9, height: 8),
        Paint()..color = note.hole,
      );
      final ring = Path()
        ..moveTo(x + 1.5, _edge + 13)
        ..cubicTo(x + 7, _edge - 4, x + 5, 1.5, x, 1.5)
        ..cubicTo(x - 5, 1.5, x - 6, _edge - 6, x - 3, _edge + 4);
      final pen = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas
        ..drawPath(
          ring,
          pen
            ..color = note.colors.cloth
            ..strokeWidth = 4,
        )
        ..drawPath(
          ring.shift(const Offset(-.6, -.6)),
          pen
            ..color = const Color(0x59FFFFFF)
            ..strokeWidth = 1.1,
        );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.note != note;
}
