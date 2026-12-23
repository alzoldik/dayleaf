import 'dart:ui';

import 'package:dayleaf/looks/art/cover_strip.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/oldtime/shapes.dart';

/// Red card printed with stars, and two staples through it.
void paintPrintedCard(Canvas canvas, double width, double height) =>
    paintCoverStrip(canvas, width, height, radius: 3, (area) {
      final (:light, :blue, :gold) = _starsOf(width, height);
      const pale = Color(0xFFF8E6BC);
      canvas
        ..drawRect(area, fill(poster))
        ..drawPath(light, fill(pale))
        ..drawPath(blue, fill(indigo))
        ..drawPath(gold, fill(mustard));
      for (final y in [-height + 3.4, -2.6]) {
        canvas.drawLine(Offset(-3, y), Offset(width + 3, y), pen(pale, 1.1));
      }
      for (final x in [width * .3, width * .7]) {
        final staple = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, -height / 2),
            width: 25,
            height: 3.2,
          ),
          const Radius.circular(1.6),
        );
        canvas
          ..drawRRect(
            staple.shift(const Offset(0, 1.6)),
            fill(const Color(0x80200A06)),
          )
          ..drawRRect(
            staple,
            Paint()
              ..shader = Gradient.linear(
                Offset(x, -height / 2 - 2),
                Offset(x, -height / 2 + 2),
                const [Color(0xFFFDFDFB), Color(0xFF8F938F)],
              ),
          );
      }
    });

typedef _Stars = ({Path light, Path blue, Path gold});

// Covers are drawn in every frame, and come in very few sizes.
final _made = <(double, double), _Stars>{};

_Stars _starsOf(double width, double height) {
  if (_made.length > 12) _made.clear();
  return _made[(width, height)] ??= () {
    const step = 21.0;
    final light = Path(), blue = Path(), gold = Path();
    for (var x = step / 2 - 3; x < width + 6; x += step) {
      final at = Offset(x, -height / 2 + .4);
      light.addPath(tentStar(7), at);
      blue.addPath(tentStar(4), at);
      gold.addPath(sided(4, 3.2), at + const Offset(step / 2, 0));
    }
    return (light: light, blue: blue, gold: gold);
  }();
}
