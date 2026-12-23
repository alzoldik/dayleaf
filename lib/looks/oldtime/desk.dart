import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/looks/art/shapes.dart';

/// Limewash above and oil paint below, as in many old homes.
void paintOldWall(Canvas canvas, Size size, double margin) {
  final Size(:width, :height) = size;
  // Between the last words of a screen and the button below them.
  final line = height - margin - 70;
  final random = Random(3);
  canvas.drawRect(Offset.zero & size, fill(const Color(0xFFAFC9BF)));
  for (var i = 0; i < 60; i++) {
    canvas.drawCircle(
      Offset(random.nextDouble() * width, random.nextDouble() * line),
      20 + random.nextDouble() * 50,
      Paint()
        ..color = i.isEven ? const Color(0x12FFFFFF) : const Color(0x0A2F5D55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );
  }
  // A crack that was there before anybody can remember.
  final crack = Path()..moveTo(width * .93, 0);
  var at = Offset(width * .93, 0);
  for (var i = 0; i < 9; i++) {
    at += Offset(
      (random.nextDouble() - .62) * 17,
      height * .013 + random.nextDouble() * 9,
    );
    crack.lineTo(at.dx, at.dy);
    if (i == 4) {
      crack
        ..relativeLineTo(9, 8)
        ..relativeLineTo(4, 11)
        ..moveTo(at.dx, at.dy);
    }
  }
  canvas
    ..drawPath(
      crack.shift(const Offset(.8, .9)),
      pen(const Color(0x4DFFFFFF), .9),
    )
    ..drawPath(crack, pen(const Color(0x4D2F5D55), .9))
    ..drawRect(
      Rect.fromLTRB(0, line, width, height),
      fill(const Color(0xFF7BA79C)),
    )
    ..drawRect(Rect.fromLTWH(0, line, width, 5), fill(const Color(0x1F000000)))
    ..drawRect(
      Rect.fromLTWH(0, line - 3, width, 3),
      fill(const Color(0xFF8A5A33)),
    );
}
