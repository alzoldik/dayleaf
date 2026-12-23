import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/looks/dracula/shapes.dart';

/// A dark wall with a web in its corner and fog along the floor.
void paintCrypt(Canvas canvas, Size size) {
  final all = Offset.zero & size;
  canvas
    ..drawRect(
      all,
      Paint()
        ..shader = Gradient.linear(all.topCenter, all.bottomCenter, const [
          Color(0xFF231C32),
          Color(0xFF14101C),
        ]),
    )
    ..drawPath(
      webShape(
        const Offset(-6, -6),
        size.shortestSide * .5,
        .04,
        pi / 2 - .08,
        threads: 8,
        rings: 6,
      ),
      Paint()
        ..color = const Color(0x17CFC2EE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  final fog = Paint()
    ..color = const Color(0x14CFC2EE)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30);
  final random = Random(3);
  for (var i = 0; i < 6; i++) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          random.nextDouble() * size.width,
          size.height * (.86 + random.nextDouble() * .16),
        ),
        width: size.width * .7,
        height: 60,
      ),
      fog,
    );
  }
}
