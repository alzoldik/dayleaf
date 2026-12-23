import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:dayleaf/app/app_theme.dart';

/// One line in the hand of the calendar. Some cut the words out and stick them
/// on, with an edge around the letters. A pen can cross it out.
class StickerText extends StatelessWidget {
  const StickerText(
    this.text, {
    super.key,
    required this.style,
    required this.direction,
    required this.pen,
    this.crossed = 0,
    this.fromRight = false,
  });

  final String text;
  final TextStyle style;
  final TextDirection direction;
  final Color pen;

  /// How far the pen has come, from 0 to 1.
  final double crossed;

  /// Where the pen starts.
  final bool fromRight;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: switch (context.kit.wordEdge) {
      final edge? => _EdgePainter(
        text,
        style,
        direction,
        MediaQuery.textScalerOf(context),
        edge,
      ),
      null => null,
    },
    foregroundPainter: crossed > 0
        ? _PenPainter(crossed, pen, fromRight)
        : null,
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textDirection: direction,
      style: style,
    ),
  );
}

class _EdgePainter extends CustomPainter {
  const _EdgePainter(
    this.text,
    this.style,
    this.direction,
    this.scaler,
    this.color,
  );

  final String text;
  final TextStyle style;
  final TextDirection direction;
  final TextScaler scaler;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final width = scaler.scale(style.fontSize!) * .24;
    void edge(Color color, Offset at, [double blur = 0]) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;
      if (blur > 0) {
        paint.maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, blur);
      }
      TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              fontFamily: style.fontFamily,
              fontFamilyFallback: style.fontFamilyFallback,
              fontSize: style.fontSize,
              height: style.height,
              letterSpacing: style.letterSpacing,
              fontVariations: style.fontVariations,
              foreground: paint,
            ),
          ),
          textDirection: direction,
          textScaler: scaler,
          maxLines: 1,
          ellipsis: '…',
        )
        ..layout(maxWidth: size.width + .01)
        ..paint(canvas, at)
        ..dispose();
    }

    edge(const Color(0x33203028), const Offset(0, 1.3), 1);
    edge(color, Offset.zero);
  }

  @override
  bool shouldRepaint(_EdgePainter old) =>
      old.text != text ||
      old.style != style ||
      old.direction != direction ||
      old.scaler != scaler ||
      old.color != color;
}

class _PenPainter extends CustomPainter {
  const _PenPainter(this.drawn, this.color, this.fromRight);

  final double drawn;
  final Color color;
  final bool fromRight;

  @override
  void paint(Canvas canvas, Size size) {
    // No hand draws a straight line.
    final line = Path()..moveTo(-4, size.height * .6);
    final step = (size.width + 8) / 4;
    line
      ..relativeQuadraticBezierTo(step * .5, -4.5, step, -1)
      ..relativeQuadraticBezierTo(step * .5, 3, step, .5)
      ..relativeQuadraticBezierTo(step * .5, -3.5, step, -1.5)
      ..relativeQuadraticBezierTo(step * .5, 2, step, 0);
    if (fromRight) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    for (final part in line.computeMetrics()) {
      canvas.drawPath(
        part.extractPath(0, part.length * drawn),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_PenPainter old) =>
      old.drawn != drawn || old.color != color || old.fromRight != fromRight;
}
