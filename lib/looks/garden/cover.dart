import 'package:flutter/painting.dart';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/looks/garden/paper.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

void paintGardenCover(Canvas canvas) {
  canvas
    ..save()
    ..clipPath(leafOutline);
  paintSoftPaper(
    canvas,
    gardenSheet(LeafColor.rice),
    LeafPaper.plain,
    small: false,
  );
  final frame = RRect.fromLTRBR(13, 15, 327, 303, const Radius.circular(9));
  canvas
    ..drawRRect(
      frame,
      Paint()
        ..color = const Color(0xFF2F5D4A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    )
    ..drawRRect(
      frame.deflate(4.5),
      Paint()
        ..color = const Color(0x732F5D4A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .9,
    );
  final name = leafText(
    'Dayleaf',
    // The name of the app is the same in every language.
    Lettering.serif.style(
      Language.english,
      66,
      height: 1,
      spacing: -1,
      color: const Color(0xFF1D2A24),
      italic: true,
    ),
  );
  name.paint(canvas, Offset(170 - name.width / 2, 212));
  canvas.restore();
}
