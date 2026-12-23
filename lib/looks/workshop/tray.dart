import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/workshop/shapes.dart';

/// A drawer of the tool cabinet, with a rubber mat in it.
void paintToolDrawer(Canvas canvas, Size size) {
  final w = size.width;
  final front = size.height * .115;
  final rim = w * .045;
  final body = size.height - front;
  RRect part(double left, double top, double right, double bottom, double r) =>
      RRect.fromLTRBR(left, top, right, bottom, Radius.circular(r));

  final outer = part(0, 0, w, body + 14, 12);
  final face = part(0, body - 22, w, size.height, 12);
  final mat = part(rim, rim, w - rim, body - rim * .35, 6);
  canvas
    ..drawRRect(
      part(8, 20, w - 8, size.height + 8, 20),
      Paint()
        ..color = const Color(0x80000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    )
    ..drawRRect(
      face,
      Paint()
        ..shader = Gradient.linear(
          Offset(0, body),
          Offset(0, size.height),
          const [Color(0xFFC9540F), Color(0xFF8E3708)],
        ),
    )
    ..drawRRect(
      outer,
      Paint()
        ..shader = Gradient.linear(
          Offset.zero,
          Offset(w, body),
          const [Color(0xFFFF8A45), Color(0xFFE8641C), Color(0xFFC24D0C)],
          const [0, .45, 1],
        ),
    )
    ..drawRRect(outer.deflate(1), pen(const Color(0x66FFFFFF), 1.4))
    ..drawRRect(mat, fill(const Color(0xFF2A2F34)))
    ..save()
    ..clipRRect(mat);

  // Rubber with small rings, so that nothing slides.
  final rings = Path();
  const step = 13.0;
  for (var row = 0; row * step < body; row++) {
    for (var x = row.isEven ? 0.0 : step / 2; x < w; x += step) {
      rings.addOval(
        Rect.fromCircle(center: Offset(x, row * step), radius: 3.1),
      );
    }
  }
  canvas
    ..drawPath(
      rings.shift(const Offset(.5, .9)),
      pen(const Color(0x66000000), 1.5),
    )
    ..drawPath(rings, pen(const Color(0x1AFFFFFF), 1.3))
    ..drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRRect(mat.inflate(40))
        ..addRRect(mat.shift(const Offset(0, 9))),
      Paint()
        ..color = const Color(0xA6000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11),
    )
    ..restore();
  final scale = min(1.0, front / 40);
  for (final (x, turn) in [(rim * .5, .3), (w - rim * .5, 1.2)]) {
    for (final y in [rim * .5, body - rim * .1]) {
      paintBolt(canvas, Offset(x, y), rim * .27, turn + y);
    }
  }
  // The handle, and a label for what is in the drawer.
  final middle = Offset(w / 2, (body + 14 + size.height) / 2);
  final grip = Rect.fromCenter(
    center: middle,
    width: w * .3,
    height: 9 * scale,
  );
  final bar = RRect.fromRectAndRadius(grip, Radius.circular(4.5 * scale));
  canvas
    ..drawRRect(bar.shift(const Offset(0, 2.4)), fill(const Color(0x66000000)))
    ..drawRRect(
      bar,
      Paint()
        ..shader = Gradient.linear(grip.topCenter, grip.bottomCenter, const [
          Color(0xFFF4F6F6),
          Color(0xFF8A969B),
        ]),
    );
}
