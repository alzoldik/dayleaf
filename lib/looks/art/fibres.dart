import 'dart:math';
import 'dart:ui';

/// Short hairs in paper, light and dark in turn.
void paintFibres(
  Canvas canvas,
  Size size, {
  required Color light,
  required Color dark,
  int count = 420,
}) {
  final random = Random(11);
  final paints = [Paint()..color = light, Paint()..color = dark];
  for (var i = 0; i < count; i++) {
    final at = Offset(
      random.nextDouble() * size.width,
      random.nextDouble() * size.height,
    );
    final along = Offset.fromDirection(
      random.nextDouble() * pi,
      1 + random.nextDouble() * 4,
    );
    canvas.drawLine(at, at + along, paints[i % 2]);
  }
}
