import 'dart:ui';

/// A sticker, drawn in a square of 80 units around the middle.
class Sticker {
  const Sticker(this.name, this.draw);

  /// Pages keep their stickers by it, so it stays the same for ever.
  final String name;
  final void Function(StickerInk ink) draw;
}

const stickerSize = 80.0;

/// Cut out with a white edge, and with a shadow as deep as it is lifted.
void paintSticker(Canvas canvas, Sticker sticker, {double lift = 0}) {
  final bounds = Rect.fromCircle(center: Offset.zero, radius: 60);
  canvas
    ..saveLayer(
      bounds.shift(Offset(0, 1.5 + lift * 8)),
      Paint()
        ..colorFilter = ColorFilter.mode(
          const Color(0xFF1D2A24).withValues(alpha: .26 - lift * .08),
          BlendMode.srcIn,
        )
        ..imageFilter = ImageFilter.blur(
          sigmaX: 1.4 + lift * 5,
          sigmaY: 1.4 + lift * 5,
        ),
    )
    ..translate(0, 1.5 + lift * 8);
  sticker.draw(_CutInk(canvas));
  canvas.restore();
  sticker
    ..draw(_CutInk(canvas))
    ..draw(StickerInk(canvas));
}

/// What a drawing is made with. Others draw the same shapes their own way.
class StickerInk {
  const StickerInk(this.canvas);

  final Canvas canvas;

  void fill(Path path, Color color) =>
      canvas.drawPath(path, Paint()..color = color);

  void line(Path path, Color color, [double width = 3]) => canvas.drawPath(
    path,
    Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );

  /// A line with nothing inside of its bend.
  void wire(Path path, Color color, [double width = 3]) =>
      line(path, color, width);
}

/// Only the white paper around the shapes.
class _CutInk extends StickerInk {
  const _CutInk(super.canvas);

  static const _white = Color(0xFFFFFFFF);

  @override
  void fill(Path path, Color color) {
    super.fill(path, _white);
    super.line(path, _white, 9);
  }

  @override
  void line(Path path, Color color, [double width = 3]) {
    super.fill(path, _white);
    super.line(path, _white, 9 + width);
  }

  @override
  void wire(Path path, Color color, [double width = 3]) =>
      super.line(path, _white, 9 + width);
}
