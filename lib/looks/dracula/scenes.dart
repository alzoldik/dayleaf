import 'dart:ui';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/looks/dracula/castle.dart';
import 'package:dayleaf/looks/dracula/count.dart';
import 'package:dayleaf/looks/dracula/night_things.dart';
import 'package:dayleaf/looks/dracula/old_things.dart';
import 'package:dayleaf/looks/dracula/stickers.dart';

/// One drawing on a page. [at] is for the left side of it.
typedef Print = ({
  void Function(StickerInk ink) draw,
  Offset at,
  double size,
  double angle,
});

Print _print(
  void Function(StickerInk ink) draw,
  double x,
  double y, [
  double size = 1,
  double angle = 0,
]) => (draw: draw, at: Offset(x, y), size: size, angle: angle);

/// Two drawings for each day, one on each side of the number.
final List<(Print, Print)> draculaScenes = [
  (_print(drawGraves, 60, 206), _print(drawSleepingBat, 57, 128)),
  (_print(drawCandelabra, 55, 190, .94), _print(drawPortrait, 56, 138, .94)),
  (_print(drawRavenTree, 56, 184, .95), _print(drawCloudyMoon, 56, 122, .94)),
  (_print(drawCat, 55, 198, .97), _print(drawWitchHat, 57, 132, .88, .06)),
  (_print(drawHangingSpider, 54, 134, .89), _print(drawCauldron, 58, 204)),
  (_print(drawCountAsleep, 53, 178, .88), _print(drawCandleAndBats, 58, 160)),
  (
    _print(drawRoseUnderGlass, 58, 186),
    _print(drawSealedLetter, 56, 134, .92, -.08),
  ),
  (_print(drawGate, 56, 186, .93), _print(drawLantern, 58, 142)),
  (_print(drawSkullOnBooks, 58, 198), _print(drawHourglass, 58, 146)),
  (_print(drawFeast, 58, 194), _print(drawKeys, 55, 142, .95)),
  (_print(_castle, 56, 257, .97), _print(_moonAndBats, 59, 122)),
  (_print(drawGhosts, 55, 174, .94), _print(drawClock, 58, 164)),
];

void _castle(StickerInk ink) => paintCastle(ink.canvas);

void _moonAndBats(StickerInk ink) {
  paintMoon(ink.canvas, Offset.zero);
  paintMoonBats(ink.canvas, Offset.zero);
}

void drawCandleAndBats(StickerInk ink) {
  ink.canvas.drawCircle(
    const Offset(0, -28),
    58,
    Paint()
      ..shader = Gradient.radial(const Offset(0, -28), 58, const [
        Color(0x66FFC861),
        Color(0x00FFC861),
      ]),
  );
  drawCandle(ink);
  drawBats(ink, const [
    (-34, -36, .62, -.2),
    (36, -52, .5, .2),
    (30, -8, .4, -.1),
  ]);
}
