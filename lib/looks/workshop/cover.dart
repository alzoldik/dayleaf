import 'dart:math';

import 'package:flutter/painting.dart';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/workshop/paper.dart';
import 'package:dayleaf/looks/workshop/plan_ink.dart';
import 'package:dayleaf/looks/workshop/shapes.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

/// The first sheet of a set of plans: what stands on it is under construction.
void paintWorkshopCover(Canvas canvas) {
  final sheet = workshopSheet(LeafColor.rice);
  canvas
    ..save()
    ..clipPath(leafOutline);
  paintPlanPaper(canvas, sheet, LeafPaper.plain, small: false);
  final ink = PlanInk(canvas, sheet);
  const middle = Offset(170, 118);

  // A dial around the place of the plane.
  final marks = Path(), long = Path();
  for (var i = 0; i < 72; i++) {
    final way = Offset.fromDirection(i * pi / 36);
    final isLong = i % 6 == 0;
    final from = middle + way * (isLong ? 82 : 86), to = middle + way * 91;
    (isLong ? long : marks)
      ..moveTo(from.dx, from.dy)
      ..lineTo(to.dx, to.dy);
  }
  final line = sheet.line;
  canvas
    ..drawCircle(middle, 91, fill(const Color(0xFFF0F1EC)))
    ..drawCircle(middle, 91, pen(sheet.ink, 1.6))
    ..drawCircle(middle, 78, pen(line.withValues(alpha: .55), .9))
    ..drawCircle(middle, 52, pen(line.withValues(alpha: .3), .8))
    ..drawPath(marks, pen(sheet.ink, .8))
    ..drawPath(long, pen(sheet.ink, 1.8));
  ink
    ..axis(58, middle.dy, 282, middle.dy)
    ..axis(middle.dx, 12, middle.dx, 216);
  final way = Path()
    ..moveTo(98, 160)
    ..quadraticBezierTo(128, 178, 158, 150);
  canvas.drawPath(way, pen(orange.withValues(alpha: .8), 1.4));

  final name = leafText(
    'Dayleaf',
    Lettering.heavy.style(
      Language.english,
      58,
      height: 1,
      spacing: -1,
      color: sheet.ink,
    ),
  );
  canvas.drawRect(
    Rect.fromCenter(
      center: const Offset(170, 246),
      width: name.width + 18,
      height: 42,
    ),
    fill(sheet.paper),
  );
  name.paint(canvas, Offset(170 - name.width / 2, 218));
  ink.measure(170 - name.width / 2, 285, 170 + name.width / 2, 285, '365');
  canvas.restore();
}
