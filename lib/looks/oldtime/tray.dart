import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/oldtime/shapes.dart';

const _pearl = Color(0xFFF7ECD2);

/// A box of walnut with mother-of-pearl in its rim, lined with green baize.
void paintInlaidBox(Canvas canvas, Size size) {
  final w = size.width;
  final front = size.height * .115;
  final rim = w * .062;
  final body = size.height - front;
  RRect part(double left, double top, double right, double bottom, double r) =>
      RRect.fromLTRBR(left, top, right, bottom, Radius.circular(r));

  final outer = part(0, 0, w, body + 12, 7);
  final lining = part(rim, rim, w - rim, body - rim * .3, 3);
  canvas
    ..drawRRect(
      part(8, 20, w - 8, size.height + 8, 18),
      Paint()
        ..color = const Color(0x733A2A18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    )
    ..drawRRect(
      part(0, body - 20, w, size.height, 7),
      Paint()
        ..shader = Gradient.linear(
          Offset(0, body),
          Offset(0, size.height),
          const [Color(0xFF6E3F1E), Color(0xFF4A2710)],
        ),
    )
    ..drawRRect(
      outer,
      Paint()
        ..shader = Gradient.linear(
          Offset.zero,
          Offset(w, body),
          const [Color(0xFF9A5C30), Color(0xFF7C4520), Color(0xFF6B3A1A)],
          const [0, .5, 1],
        ),
    );

  // Triangles and stars in a band that runs all around.
  final band = Path(), pearls = Path(), darks = Path(), golds = Path();
  final middle = rim * .5, half = rim * .3;
  final bottom = body + rim * .16;
  final sides = [
    (Offset(rim * .2, middle), Offset(w - rim * .2, middle)),
    (Offset(rim * .2, bottom), Offset(w - rim * .2, bottom)),
    (Offset(middle, rim * .9), Offset(middle, body - rim * .3)),
    (Offset(w - middle, rim * .9), Offset(w - middle, body - rim * .3)),
  ];
  for (final (from, to) in sides) {
    final length = (to - from).distance;
    final count = (length / (rim * 1.5)).round();
    final step = length / count;
    final angle = (to - from).direction;
    band.addPath(
      moved(box(length / 2, 0, length, half * 2, 0), from, angle: angle),
      Offset.zero,
    );
    for (var i = 0; i < count; i++) {
      final at = from + Offset.fromDirection(angle, step * (i + .5));
      for (final (x, way) in [(-step * .3, 1.0), (step * .3, -1.0)]) {
        pearls.addPath(
          moved(
            lines([
              x - step * .17 * way, -half * .78, //
              x + step * .17 * way, 0,
              x - step * .17 * way, half * .78,
            ], close: true),
            at,
            angle: angle,
          ),
          Offset.zero,
        );
      }
      pearls.addPath(tentStar(half * .86), at);
      darks.addPath(tentStar(half * .46), at);
      final joint = from + Offset.fromDirection(angle, step * i);
      golds.addPath(sided(4, half * .5), joint);
    }
  }
  canvas
    ..drawPath(band, fill(const Color(0xFF2F180B)))
    ..drawPath(band, pen(brass, 1))
    ..drawPath(pearls, fill(_pearl))
    ..drawPath(darks, fill(const Color(0xFFA5462B)))
    ..drawPath(golds, fill(mustard))
    ..drawRRect(outer.deflate(.8), pen(const Color(0x40FFFFFF), 1.3))
    ..drawRRect(lining, fill(const Color(0xFF25564E)))
    ..save()
    ..clipRRect(lining);
  // The hairs of the cloth.
  final random = Random(7);
  final hairs = Path();
  for (var i = 0; i < 420; i++) {
    final x = random.nextDouble() * w, y = random.nextDouble() * body;
    hairs
      ..moveTo(x, y)
      ..relativeLineTo(1.6 - random.nextDouble() * 3.2, 1.8);
  }
  canvas
    ..drawPath(hairs, pen(const Color(0x1FE3F2E4), .8))
    ..drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRRect(lining.inflate(40))
        ..addRRect(lining.shift(const Offset(0, 9))),
      Paint()
        ..color = const Color(0x8C06140F)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11),
    )
    ..restore()
    ..drawRRect(lining, pen(brass, 1.2));

  // A lock in the front.
  final lock = Offset(w / 2, (body + 12 + size.height) / 2);
  final scale = min(1.0, front / 40);
  final plate = moved(
    union([tentStar(13), oval(0, 0, 18, 18)]),
    lock,
    scale: scale,
  );
  canvas
    ..drawPath(plate.shift(const Offset(0, 1.6)), fill(const Color(0x66000000)))
    ..drawPath(plate, fill(mustard))
    ..drawPath(plate, pen(brassShade, 1))
    ..drawPath(
      moved(
        union([oval(0, -2.4, 5, 5), box(0, 2, 2.4, 7, .6)]),
        lock,
        scale: scale,
      ),
      fill(coffee),
    );
}
