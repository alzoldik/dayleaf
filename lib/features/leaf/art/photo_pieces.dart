import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/features/leaf/art/washi.dart';
import 'package:dayleaf/features/photos/data/photo_art.dart';
import 'package:dayleaf/features/photos/logic/photo_shelf.dart';
import 'package:dayleaf/looks/looks.dart';

/// Photos are a little larger than drawn stickers, as they have finer detail.
const _photoSize = 100.0;

Image? _photo(String name) => switch (PhotoArt.idIn(name)) {
  final String id => photoShelf[id],
  null => null,
};

Size stickerSizeOf(String name) {
  final photo = _photo(name);
  if (photo == null) return const Size.square(stickerSize);
  return Size(photo.width.toDouble(), photo.height.toDouble()) *
      (_photoSize / max(photo.width, photo.height));
}

/// Draws a sticker by its name, drawn or made from a photo. A picture that is
/// gone leaves its place empty.
void paintStickerNamed(Canvas canvas, String name, {double lift = 0}) {
  final photo = _photo(name);
  if (photo == null) {
    final sticker = stickerNamed(name);
    if (sticker != null) paintSticker(canvas, sticker, lift: lift);
    return;
  }
  final size = stickerSizeOf(name);
  final target = Rect.fromCenter(
    center: Offset.zero,
    width: size.width,
    height: size.height,
  );
  final source =
      Offset.zero & Size(photo.width.toDouble(), photo.height.toDouble());
  canvas
    ..drawImageRect(
      photo,
      source,
      target.shift(Offset(0, 1.5 + lift * 8)),
      Paint()
        ..colorFilter = ColorFilter.mode(
          const Color(0xFF1D2A24).withValues(alpha: .28 - lift * .08),
          BlendMode.srcIn,
        )
        ..imageFilter = ImageFilter.blur(
          sigmaX: 1.4 + lift * 5,
          sigmaY: 1.4 + lift * 5,
        ),
    )
    ..drawImageRect(
      photo,
      source,
      target,
      Paint()..filterQuality = FilterQuality.medium,
    );
}

void paintTapeNamed(
  Canvas canvas,
  String name,
  double length, {
  double lift = 0,
}) {
  final photo = _photo(name);
  if (photo == null) {
    final washi = tapeNamed(name);
    if (washi != null) paintTape(canvas, washi, length, lift: lift);
    return;
  }
  paintStrip(canvas, length, lift: lift, (from, to) {
    final scale = tapeHeight / photo.height;
    canvas.drawRect(
      Rect.fromLTRB(from, -tapeHeight / 2, to, tapeHeight / 2),
      Paint()
        ..filterQuality = FilterQuality.medium
        // Every second copy is turned around, so the ends always meet.
        ..shader = ImageShader(
          photo,
          TileMode.mirror,
          TileMode.clamp,
          Float64List.fromList([
            scale, 0, 0, 0, //
            0, scale, 0, 0,
            0, 0, 1, 0,
            from, -tapeHeight / 2, 0, 1,
          ]),
        ),
    );
  });
}
