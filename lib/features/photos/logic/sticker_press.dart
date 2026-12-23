import 'dart:math';
import 'dart:ui';

/// What a sticker is printed on.
enum StickerFinish { classic, holographic, vintage, stamp }

/// The longest side of a finished sticker, in pixels.
const stickerPixels = 480.0;
const _edge = 17.0;

/// Prints a picture as a sticker with a white edge that follows its shape.
/// A picture without a cut-out subject gets round corners.
Future<Image> pressSticker(
  Image picture,
  StickerFinish finish, {
  required bool isCutOut,
}) {
  final scale =
      (stickerPixels - _edge * 2) / max(picture.width, picture.height);
  final inner = Size(picture.width * scale, picture.height * scale);
  final area = const Offset(_edge, _edge) & inner;
  final whole = Size(inner.width + _edge * 2, inner.height + _edge * 2);
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);

  void drawPicture(Offset shift, Paint paint) {
    final target = area.shift(shift);
    if (!isCutOut) {
      canvas
        ..save()
        ..clipRRect(RRect.fromRectAndRadius(target, const Radius.circular(34)));
    }
    canvas.drawImageRect(
      picture,
      Offset.zero & Size(picture.width.toDouble(), picture.height.toDouble()),
      target,
      paint..filterQuality = FilterQuality.medium,
    );
    if (!isCutOut) canvas.restore();
  }

  // The shape again and again around itself makes an edge of an even width.
  final white = Paint()
    ..colorFilter = const ColorFilter.mode(Color(0xFFFFFFFF), BlendMode.srcIn);
  for (final reach in [_edge * .55, _edge * .92]) {
    for (var i = 0; i < 36; i++) {
      drawPicture(Offset.fromDirection(i * pi / 18, reach), white);
    }
  }

  canvas.saveLayer(area, Paint());
  drawPicture(
    Offset.zero,
    Paint()
      ..colorFilter = switch (finish) {
        StickerFinish.classic || StickerFinish.holographic => null,
        StickerFinish.vintage => const ColorFilter.matrix(_vintage),
        StickerFinish.stamp => const ColorFilter.matrix(_stamp),
      },
  );
  if (finish == StickerFinish.holographic) _paintRainbow(canvas, area);
  canvas.restore();

  final drawing = recorder.endRecording();
  final image = drawing.toImage(whole.width.ceil(), whole.height.ceil());
  return image.whenComplete(drawing.dispose);
}

/// Bands of colour and light that stay inside the picture.
void _paintRainbow(Canvas canvas, Rect area) {
  const colors = [
    Color(0xFFFF7FB0),
    Color(0xFFFFD66B),
    Color(0xFF7DF0B8),
    Color(0xFF6FC8FF),
    Color(0xFFC08BFF),
    Color(0xFFFF7FB0),
  ];
  canvas
    // srcATop keeps the see-through parts of the layer see-through.
    ..saveLayer(area, Paint()..blendMode = BlendMode.srcATop)
    ..drawRect(
      area,
      Paint()
        ..shader = Gradient.linear(
          area.topLeft,
          area.topLeft + const Offset(170, 230),
          [for (final color in colors) color.withValues(alpha: .42)],
          [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)],
          TileMode.repeated,
        ),
    )
    ..drawRect(
      area,
      Paint()
        ..shader = Gradient.linear(
          area.topLeft,
          area.topLeft + const Offset(120, 60),
          const [Color(0x00FFFFFF), Color(0x73FFFFFF), Color(0x00FFFFFF)],
          const [.38, .5, .62],
          TileMode.repeated,
        ),
    )
    ..restore();
}

/// A strip of tape cut from a photo: four and a half times as long as it is high.
const tapePixels = Size(576, 128);

/// Cuts a strip out of a photo that is shown over [photoArea]. The strip lies
/// around [center], [width] long and turned by [angle].
Future<Image> cutTape(
  Image photo, {
  required Rect photoArea,
  required Offset center,
  required double width,
  required double angle,
}) {
  final recorder = PictureRecorder();
  Canvas(recorder)
    ..clipRect(Offset.zero & tapePixels)
    ..scale(tapePixels.width / width)
    ..translate(width / 2, width / 2 / tapePixels.aspectRatio)
    ..rotate(-angle)
    ..translate(-center.dx, -center.dy)
    ..drawImageRect(
      photo,
      Offset.zero & Size(photo.width.toDouble(), photo.height.toDouble()),
      photoArea,
      Paint()..filterQuality = FilterQuality.medium,
    );
  final drawing = recorder.endRecording();
  return drawing
      .toImage(tapePixels.width.round(), tapePixels.height.round())
      .whenComplete(drawing.dispose);
}

/// Warm, soft and a little faded.
const _vintage = <double>[
  .55, .38, .12, 0, 26, //
  .28, .58, .10, 0, 16,
  .20, .34, .32, 0, 10,
  0, 0, 0, 1, 0,
];

/// One dark green ink on pale paper.
const _stamp = <double>[
  .34, .62, .14, 0, -6, //
  .28, .52, .12, 0, 32,
  .30, .55, .12, 0, 14,
  0, 0, 0, 1, 0,
];
