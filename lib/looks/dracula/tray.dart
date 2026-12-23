import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/dracula/shapes.dart';

/// A black box lined with red velvet, buttoned as in a coffin.
void paintVelvetBox(Canvas canvas, Size size) {
  final w = size.width;
  final front = size.height * .115;
  final rim = w * .045;
  final body = size.height - front;
  RRect part(double left, double top, double right, double bottom, double r) =>
      RRect.fromLTRBR(left, top, right, bottom, Radius.circular(r));

  final outer = part(0, 0, w, body + 14, 14);
  final face = part(0, body - 22, w, size.height, 14);
  final inside = part(rim, rim, w - rim, body - rim * .35, 7);
  Shader lacquer(Rect area) => Gradient.linear(
    area.topLeft,
    area.bottomRight,
    const [Color(0xFF453A56), Color(0xFF231C30), Color(0xFF17121F)],
    const [0, .4, 1],
  );

  canvas
    ..drawRRect(
      part(8, 20, w - 8, size.height + 8, 22),
      Paint()
        ..color = const Color(0x8C000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    )
    ..drawRRect(face, fill(const Color(0xFF1D172A)))
    ..drawRRect(face.deflate(.8), pen(const Color(0x24CFC2EE), 1.2))
    ..drawRRect(outer, Paint()..shader = lacquer(outer.outerRect))
    ..drawRRect(outer.deflate(1), pen(const Color(0x40CFC2EE), 1.4))
    ..drawRRect(outer.deflate(rim * .56), pen(gold, 1.2))
    ..drawRRect(inside, fill(const Color(0xFF7A1226)))
    ..save()
    ..clipRRect(inside);

  // Each cushion is lit from its upper left and pulled in at its buttons.
  final gap = w / 6.2;
  final buttons = <Offset>[];
  for (var row = -1; row * gap / 2 < body + gap; row++) {
    for (var column = -1; column < 9; column++) {
      final at = Offset(
        column * gap + (row.isEven ? 0 : gap / 2),
        row * gap / 2,
      );
      buttons.add(at);
      final cushion = Rect.fromCenter(
        center: at + Offset(0, gap / 2),
        width: gap,
        height: gap,
      );
      canvas.drawPath(
        lines([
          cushion.center.dx, cushion.top, cushion.right, cushion.center.dy, //
          cushion.center.dx, cushion.bottom, cushion.left, cushion.center.dy,
        ], close: true),
        Paint()
          ..shader = Gradient.radial(
            cushion.center - Offset(gap * .1, gap * .14),
            gap * .56,
            const [Color(0xFFC02A44), Color(0xFF951A31), Color(0xFF5A0B1A)],
            const [0, .55, 1],
          ),
      );
    }
  }
  for (final at in buttons) {
    canvas
      ..drawCircle(
        at + const Offset(0, 1.6),
        4.4,
        fill(const Color(0x80200008)),
      )
      ..drawCircle(at, 3.8, fill(const Color(0xFFA51E37)))
      ..drawCircle(
        at - const Offset(1, 1.2),
        1.2,
        fill(const Color(0x99FFB3BE)),
      );
  }
  // Walls throw their shade on the velvet.
  canvas
    ..drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRRect(inside.inflate(40))
        ..addRRect(inside.shift(const Offset(0, 9))),
      Paint()
        ..color = const Color(0xB3100409)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    )
    ..restore()
    // The lock on the front.
    ..drawRRect(
      part(w / 2 - 15, body - 2, w / 2 + 15, size.height - 9, 5),
      Paint()
        ..shader = Gradient.linear(
          Offset(0, body),
          Offset(0, size.height),
          const [Color(0xFFF2CC7B), Color(0xFFA97722)],
        ),
    )
    ..drawPath(
      moved(
        batShape,
        Offset(w / 2, (body + size.height) / 2 - 4),
        scale: min(1, front / 44) * .6,
      ),
      fill(const Color(0xFF231C30)),
    );
}
