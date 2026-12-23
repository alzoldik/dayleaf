import 'dart:ui';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/looks/dracula/paper.dart';
import 'package:dayleaf/looks/dracula/scenes.dart';
import 'package:dayleaf/shared/dates.dart';

/// Neighbouring days never share a scene, and after twelve days the two
/// drawings have changed their sides.
void paintNightArt(Canvas canvas, DateTime day, CryptSheet sheet) {
  final number = daysBetween(DateTime(2000), day);
  final count = draculaScenes.length;
  final (first, second) = draculaScenes[(number * 5) % count];
  final isTurned = (number ~/ count).isOdd;
  // On light paper it looks engraved.
  if (!sheet.isDark) {
    canvas.saveLayer(
      Offset.zero & leafSize,
      Paint()..colorFilter = _engraved(sheet.ink, sheet.paper),
    );
  }
  for (final (print, isRight) in [(first, isTurned), (second, !isTurned)]) {
    final x = isRight ? leafSize.width - print.at.dx : print.at.dx;
    canvas
      ..save()
      ..translate(x, print.at.dy)
      ..rotate(isRight ? -print.angle : print.angle)
      ..scale(print.size);
    print.draw(StickerInk(canvas));
    canvas.restore();
  }
  if (!sheet.isDark) canvas.restore();
}

/// Everything between the ink and the paper, by how light it was. Some of its
/// colour stays, as if it had been painted by hand.
ColorFilter _engraved(Color ink, Color paper) {
  const own = .36;
  List<double> row(int channel, double dark, double light) {
    final way = (light - dark) * (1 - own);
    return [
      for (final (i, share) in const [.35, .5, .15].indexed)
        share * way + (i == channel ? own : 0),
      0,
      dark * 255 * (1 - own),
    ];
  }

  return ColorFilter.matrix([
    ...row(0, ink.r, paper.r),
    ...row(1, ink.g, paper.g),
    ...row(2, ink.b, paper.b),
    0, 0, 0, 1, 0, //
  ]);
}
