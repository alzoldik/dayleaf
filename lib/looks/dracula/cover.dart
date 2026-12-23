import 'dart:ui';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/dracula/castle.dart';
import 'package:dayleaf/looks/dracula/paper.dart';
import 'package:dayleaf/looks/dracula/shapes.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

/// A full moon over a wood without leaves.
void paintDraculaCover(Canvas canvas) {
  final sheet = draculaSheet(LeafColor.rice);
  canvas
    ..save()
    ..clipPath(leafOutline);
  paintCryptPaper(canvas, sheet, LeafPaper.plain, small: false);
  paintMoon(canvas, const Offset(170, 116), radius: 76);

  final stars = Path();
  for (final (x, y, size) in const [
    (46.0, 62.0, 6.0), (72.0, 118.0, 4.0), (40.0, 168.0, 5.0), //
    (290.0, 54.0, 5.0), (304.0, 122.0, 6.4), (276.0, 170.0, 4.0),
    (88.0, 40.0, 3.4), (252.0, 36.0, 3.6),
  ]) {
    stars.addPath(star(4, size, size * .3), Offset(x, y));
  }
  canvas
    ..drawPath(stars, fill(moonlight))
    ..save()
    ..clipRect(const Rect.fromLTRB(9, 9, 331, 307.4));
  for (final (x, size) in const [
    (30.0, 1.5), (62.0, 1.0), (312.0, 1.45), (282.0, 1.05), //
  ]) {
    canvas
      ..save()
      ..translate(x, 304)
      ..scale(x > 170 ? -1 : 1, 1);
    paintBareTree(canvas, size, const Color(0xFF17121F));
    canvas.restore();
  }
  canvas
    ..drawPath(
      Path()
        ..moveTo(0, 310)
        ..lineTo(0, 286)
        ..quadraticBezierTo(80, 300, 170, 293)
        ..quadraticBezierTo(260, 286, 340, 290)
        ..lineTo(340, 310)
        ..close(),
      fill(const Color(0xFF17121F)),
    )
    ..restore();
  final name = leafText(
    'Dayleaf',
    Lettering.gothic.style(Language.english, 64, height: 1, color: sheet.ink),
  );
  name.paint(canvas, Offset(170 - name.width / 2, 214));
  canvas.restore();
}
