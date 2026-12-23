import 'dart:ui';

import 'package:dayleaf/looks/art/cover_strip.dart';
import 'package:dayleaf/looks/workshop/shapes.dart';

/// Brown leather that is held by four bolts.
void paintBoltedLeather(Canvas canvas, double width, double height) =>
    paintCoverStrip(canvas, width, height, (area) {
      const thread = Color(0xFFE9B676);
      paintLeather(
        canvas,
        area,
        const Color(0xFF94592F),
        const Color(0xFF5E351A),
      );
      paintStitches(canvas, width, -4.6, thread);
      paintStitches(canvas, width, -height + 4.2, thread);
      for (final x in [14.0, width * .32, width * .68, width - 14]) {
        paintBolt(canvas, Offset(x, -height / 2), 6.2, x * .7);
      }
    });
