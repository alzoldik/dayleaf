import 'dart:math';

import 'package:flutter/painting.dart';

import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/art/slipped_ink.dart';
import 'package:dayleaf/looks/workshop/paper.dart';

/// Draws as on a plan, with all that a plan needs.
class PlanInk extends SlippedInk {
  const PlanInk(super.canvas, PlanSheet super.sheet, [super.scale]);

  @override
  PlanInk scaled(double by) => PlanInk(canvas, sheet as PlanSheet, scale * by);

  /// On dark sheets only what is hot keeps its colour, as on a blueprint.
  @override
  Color tone(Color color) {
    if (!sheet.isDark) return color;
    final own = HSVColor.fromColor(color);
    final isHot = own.saturation > .72 && own.hue < 52;
    return isHot
        ? Color.lerp(paper, color, .86)!
        : Color.lerp(paper, ink, color.computeLuminance() * .42)!;
  }

  /// The middle of something round.
  void axis(double x1, double y1, double x2, double y2) {
    final from = Offset(x1, y1), to = Offset(x2, y2);
    final length = (to - from).distance;
    final way = (to - from) / length;
    final dashes = Path();
    void dash(double start, double end) {
      final a = from + way * start, b = from + way * min(end, length);
      dashes
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy);
    }

    for (var d = 0.0; d < length; d += 12) {
      dash(d, d + 7);
      if (d + 9.2 < length) dash(d + 9.2, d + 9.8);
    }
    final color = sheet.isDark
        ? (sheet as PlanSheet).line
        : const Color(0xFFB04618);
    canvas.drawPath(dashes, pen(color.withValues(alpha: .6), .8 / scale));
  }

  /// How long something is, between two arrows.
  void measure(double x1, double y1, double x2, double y2, String words) {
    final from = Offset(x1, y1), to = Offset(x2, y2);
    final way = (to - from) / (to - from).distance;
    final side = Offset(-way.dy, way.dx);
    final heads = Path(),
        bars = Path()..addPath(lines([x1, y1, x2, y2]), Offset.zero);
    for (final (end, turn) in [(from, 5.0), (to, -5.0)]) {
      final back = end + way * turn;
      heads.addPolygon([end, back + side * 1.7, back - side * 1.7], true);
      final a = end - side * 4, b = end + side * 4;
      bars
        ..moveTo(a.dx, a.dy)
        ..lineTo(b.dx, b.dy);
    }
    final text = leafText(
      words,
      TextStyle(
        fontFamily: 'Changa',
        fontSize: 8.4,
        height: 1,
        color: ink,
        fontVariations: const [FontVariation.weight(600)],
      ),
    );
    final middle = (from + to) / 2;
    canvas
      ..drawPath(bars, pen(ink, .8))
      ..drawPath(heads, Paint()..color = ink)
      ..save()
      ..translate(middle.dx, middle.dy)
      ..rotate(way.dx.abs() < .5 ? -pi / 2 : 0)
      ..drawRect(
        Rect.fromCenter(center: Offset.zero, width: text.width + 5, height: 8),
        Paint()..color = paper,
      );
    text.paint(canvas, Offset(-text.width / 2, .8 - text.height / 2));
    canvas.restore();
  }
}
