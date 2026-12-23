import 'package:flutter/painting.dart';

/// A strip of green cloth with two brass eyelets.
void paintCloth(Canvas canvas, double width, double height) {
  final strip = RRect.fromLTRBAndCorners(
    -3,
    -height,
    width + 3,
    1,
    topLeft: const Radius.circular(7),
    topRight: const Radius.circular(7),
    bottomLeft: const Radius.circular(2),
    bottomRight: const Radius.circular(2),
  );
  canvas
    ..drawRRect(
      strip.shift(const Offset(0, 2.5)),
      Paint()
        ..color = const Color(0x401D2A24)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    )
    ..drawRRect(strip, Paint()..color = const Color(0xFF2F5D4A));
  final weave = Paint()
    ..color = const Color(0x12FFFFFF)
    ..strokeWidth = .7;
  for (var y = -height + 2; y < 0; y += 2.4) {
    canvas.drawLine(Offset(-3, y), Offset(width + 3, y), weave);
  }
  final stitch = Paint()
    ..color = const Color(0x80DCE7D5)
    ..strokeWidth = 1
    ..strokeCap = StrokeCap.round;
  for (var x = 6.0; x < width - 4; x += 8) {
    canvas.drawLine(Offset(x, -4.5), Offset(x + 4, -4.5), stitch);
  }
  for (final x in [width * .32, width * .68]) {
    final center = Offset(x, -14.5);
    canvas
      ..drawCircle(
        center + const Offset(0, .8),
        4.6,
        Paint()..color = const Color(0x55000000),
      )
      ..drawCircle(center, 4.4, Paint()..color = const Color(0xFFD9B36A))
      ..drawCircle(center, 1.9, Paint()..color = const Color(0xFF1F4034));
  }
}
