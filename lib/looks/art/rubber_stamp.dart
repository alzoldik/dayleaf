import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/looks/art/shapes.dart';

/// Ink from a rubber stamp never covers everything. It comes in with [press].
void paintRubber(Canvas canvas, Rect area, double press, VoidCallback draw) {
  canvas.saveLayer(
    area,
    Paint()..color = Color.fromRGBO(255, 255, 255, .88 * min(1, press * 1.4)),
  );
  draw();
  final random = Random(8);
  Offset any() => Offset(
    area.left + random.nextDouble() * area.width,
    area.top + random.nextDouble() * area.height,
  );
  final gone = Paint()..blendMode = BlendMode.dstOut;
  final specks = Path();
  for (var i = 0; i < 320; i++) {
    specks.addOval(
      Rect.fromCircle(center: any(), radius: .2 + random.nextDouble() * .6),
    );
  }
  canvas.drawPath(specks, gone..color = const Color(0xB3000000));
  for (var i = 0; i < 7; i++) {
    canvas.drawPath(
      blob(random, 3 + random.nextDouble() * 4).shift(any()),
      gone..color = const Color(0x4D000000),
    );
  }
  canvas.restore();
}
