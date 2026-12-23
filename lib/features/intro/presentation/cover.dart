import 'package:flutter/painting.dart';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

/// Where the leaf sits on the cover, before it wakes up and flies off.
const coverLeaf = Offset(170, 118);
const coverLeafSize = 164.0;

/// The first sheet of the pad.
void paintCover(Canvas canvas) {
  canvas
    ..save()
    ..clipPath(leafOutline);
  paintPaper(canvas, LeafColor.rice, LeafPaper.plain);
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
    Lettering.title.style(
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
