import 'dart:ui';

import 'package:dayleaf/looks/art/cover_strip.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/dracula/shapes.dart';

/// Black leather with red stitching and two silver bats.
void paintBlackLeather(Canvas canvas, double width, double height) =>
    paintCoverStrip(canvas, width, height, (area) {
      const thread = Color(0xFFD5293F);
      paintLeather(
        canvas,
        area,
        const Color(0xFF3A3144),
        const Color(0xFF120E19),
      );
      paintStitches(canvas, width, -4.6, thread);
      paintStitches(canvas, width, -height + 4.2, thread);
      for (final x in [width * .32, width * .68]) {
        final bat = _bat.shift(Offset(x, -height / 2));
        canvas
          ..drawPath(
            bat.shift(const Offset(0, 1.4)),
            Paint()..color = const Color(0xCC000000),
          )
          ..drawPath(
            bat,
            Paint()
              ..shader = Gradient.linear(
                Offset(x, -height / 2 - 7),
                Offset(x, -height / 2 + 7),
                const [Color(0xFFF1F0F6), Color(0xFF8D8A9C)],
              ),
          );
      }
    });

final _bat = moved(batShape, Offset.zero, scale: .8);
