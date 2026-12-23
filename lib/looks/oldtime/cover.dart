import 'dart:math';

import 'package:flutter/painting.dart';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/oldtime/paper.dart';
import 'package:dayleaf/looks/oldtime/shapes.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

/// The front of a wall calendar: rays, a ring of patchwork and a loud name.
void paintOldtimeCover(Canvas canvas) {
  final sheet = oldtimeSheet(LeafColor.rice);
  const middle = Offset(170, 116);
  const outer = 91.0, inner = 77.0;
  canvas
    ..save()
    ..clipPath(leafOutline);
  paintOldPaper(canvas, sheet, LeafPaper.plain, small: false);

  final rays = Path();
  for (var i = 0; i < 18; i++) {
    final from = i * pi / 9 - pi / 36, to = from + pi / 18;
    rays.addPolygon([
      middle,
      middle + Offset.fromDirection(from, inner + 4),
      middle + Offset.fromDirection(to, inner + 4),
    ], true);
  }
  final teeth = Path(), beads = Path();
  const count = 30;
  for (var i = 0; i < count; i++) {
    final way = i * 2 * pi / count;
    Offset at(double angle, double radius) =>
        middle + Offset.fromDirection(way + angle, radius);
    teeth.addPolygon([
      at(-pi / count, inner + 1.4),
      at(pi / count, inner + 1.4),
      at(0, outer - 3),
    ], true);
    beads.addOval(
      Rect.fromCircle(center: at(pi / count, outer - 4.6), radius: 1.5),
    );
  }
  canvas
    ..drawCircle(middle, outer, fill(poster))
    ..drawPath(teeth, fill(cream))
    ..drawPath(beads, fill(mustard))
    ..drawCircle(middle, inner, fill(const Color(0xFFF6DDA0)))
    ..save()
    ..clipPath(oval(middle.dx, middle.dy, inner * 2, inner * 2))
    ..drawPath(rays, fill(const Color(0xFFEBB45C)))
    ..restore()
    ..drawCircle(middle, inner, pen(coffee, 1.6))
    ..drawCircle(middle, outer, pen(coffee, 1.8));

  final name = leafText(
    'Dayleaf',
    Lettering.press.style(
      Language.english,
      60,
      height: 1,
      spacing: -.5,
      color: sheet.ink,
    ),
  );
  name.paint(canvas, Offset(170 - name.width / 2, 211));
  final ornament = Path();
  for (final way in [-1.0, 1.0]) {
    ornament
      ..moveTo(170 + way * 15, 285)
      ..lineTo(170 + way * 104, 285);
  }
  canvas
    ..drawPath(ornament, pen(sheet.second, 1.4))
    ..drawPath(tentStar(7).shift(const Offset(170, 285)), fill(sheet.second))
    ..drawPath(
      Path()
        ..addPath(sided(4, 3.4), const Offset(64, 285))
        ..addPath(sided(4, 3.4), const Offset(276, 285)),
      fill(sheet.second),
    )
    ..restore();
}
