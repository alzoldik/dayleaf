import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/leaf/art/tint_prints.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';

/// The strip: toothed ends, and a print that is quiet behind the words.
class EventTape extends CustomPainter {
  const EventTape(this.tint, {this.done = 0, required this.fromRight});

  final EventTint tint;

  /// It fades from 0 to 1, when the task is done.
  final double done;
  final bool fromRight;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = eventColors(tint);
    const depth = 3.6;
    final teeth = (size.height / 6).round();
    final tooth = size.height / teeth;
    final strip = Path()..moveTo(0, 0);
    strip.lineTo(size.width, 0);
    for (var i = 0; i < teeth; i++) {
      strip
        ..lineTo(size.width - depth, tooth * (i + .5))
        ..lineTo(size.width, tooth * (i + 1));
    }
    strip.lineTo(0, size.height);
    for (var i = teeth; i > 0; i--) {
      strip
        ..lineTo(depth, tooth * (i - .5))
        ..lineTo(0, tooth * (i - 1));
    }
    strip.close();

    final (:path, :pen) = tintPrint(tint, Offset.zero & size, scale: 1.25);
    final fade = 1 - done * .5;
    Color print(double alpha) => colors.ink.withValues(alpha: alpha * fade);
    final (start, end) = fromRight
        ? (Offset(size.width, 0), Offset.zero)
        : (Offset.zero, Offset(size.width, 0));
    canvas
      ..drawPath(
        strip.shift(const Offset(0, 1.6)),
        Paint()
          ..color = const Color(0x2E1D2A24)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8),
      )
      ..save()
      ..clipPath(strip)
      ..drawRect(
        Offset.zero & size,
        Paint()..color = Color.lerp(colors.paper, AppColors.card, done * .45)!,
      )
      ..drawPath(
        path,
        printPaint(pen)
          ..shader = ui.Gradient.linear(
            start,
            end,
            [print(.28), print(.1), print(.1), print(.5)],
            const [0, .14, .64, 1],
          ),
      )
      ..drawRect(
        Rect.fromLTWH(0, 0, size.width, 4),
        Paint()..color = const Color(0x3DFFFFFF),
      )
      ..drawRect(
        Rect.fromLTWH(0, size.height - 2.5, size.width, 2.5),
        Paint()..color = const Color(0x0F000000),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(EventTape old) =>
      old.tint != tint || old.done != done || old.fromRight != fromRight;
}
