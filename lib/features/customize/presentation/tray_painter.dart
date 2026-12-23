import 'dart:math';

import 'package:flutter/rendering.dart';

/// A wooden tray lined with green felt, seen a little from the front.
class TrayPainter extends CustomPainter {
  const TrayPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final front = size.height * .115;
    final rim = w * .045;
    final body = size.height - front;

    RRect box(double left, double top, double right, double bottom, double r) =>
        RRect.fromLTRBR(left, top, right, bottom, Radius.circular(r));

    final outer = box(0, 0, w, body + 14, 20);
    final face = box(0, body - 22, w, size.height, 20);
    final felt = box(rim, rim, w - rim, body - rim * .35, 11);

    canvas.drawRRect(
      box(8, 20, w - 8, size.height + 8, 22),
      Paint()
        ..color = const Color(0x4D1D2A24)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );
    _wood(canvas, face, const Color(0xFF9A6A42), 3);
    canvas.drawRRect(
      face,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0x38000000)],
        ).createShader(face.outerRect),
    );
    _wood(canvas, outer, const Color(0xFFB98556), 8);
    canvas
      ..drawRRect(
        outer.deflate(1),
        Paint()
          ..color = const Color(0x40FFFFFF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      )
      ..drawRRect(felt, Paint()..color = const Color(0xFF3E6B57));

    // Walls throw their shade on the felt.
    canvas
      ..save()
      ..clipRRect(felt)
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRRect(felt.inflate(40))
          ..addRRect(felt.shift(const Offset(0, 9))),
        Paint()
          ..color = const Color(0x7A10201A)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11),
      );
    final random = Random(3);
    final hair = Paint()
      ..color = const Color(0x14FFFFFF)
      ..strokeWidth = .8;
    for (var i = 0; i < 700; i++) {
      final at = Offset(random.nextDouble() * w, random.nextDouble() * body);
      canvas.drawLine(
        at,
        at + Offset.fromDirection(random.nextDouble() * pi, 3),
        hair,
      );
    }
    canvas.restore();
  }

  void _wood(Canvas canvas, RRect shape, Color color, int seed) {
    final random = Random(seed);
    final box = shape.outerRect;
    canvas
      ..save()
      ..clipRRect(shape)
      ..drawRect(box, Paint()..color = color);
    for (var y = box.top; y < box.bottom; y += 2.5 + random.nextDouble() * 4) {
      final path = Path()..moveTo(box.left, y);
      for (var x = box.left; x < box.right; x += box.width / 4) {
        path.relativeQuadraticBezierTo(
          box.width / 8,
          random.nextDouble() * 5 - 2.5,
          box.width / 4,
          0,
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = Color.fromRGBO(70, 38, 16, .08 + random.nextDouble() * .14)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .6 + random.nextDouble(),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(TrayPainter old) => false;
}
