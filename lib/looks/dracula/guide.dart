import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/looks/dracula/stickers.dart';

/// A bat that beats its wings, and faster while it is on its way.
void paintBatGuide(Canvas canvas, double width, double seconds, double flying) {
  final calm = .3 * sin(seconds * 2.6);
  final fast = sin(seconds * 17);
  canvas
    ..save()
    ..scale(width / 80);
  drawFlyingBat(_Moonlit(canvas), calm + (fast - calm) * flying);
  drawFlyingBat(StickerInk(canvas), calm + (fast - calm) * flying);
  canvas.restore();
}

/// A thin light edge, so it does not get lost in the night.
class _Moonlit extends StickerInk {
  const _Moonlit(super.canvas);

  static const _light = Color(0xFFB7A5E3);

  @override
  void fill(Path path, Color color) => super.line(path, _light, 2.2);

  @override
  void line(Path path, Color color, [double width = 3]) {}
}
