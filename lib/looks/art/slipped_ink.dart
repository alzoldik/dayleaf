import 'dart:math';

import 'package:flutter/painting.dart';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/look_kit.dart';

/// Prints a drawing on a page: thin lines of ink, and colours that slipped a
/// little under them.
abstract class SlippedInk extends StickerInk {
  const SlippedInk(super.canvas, this.sheet, [this.scale = 1]);

  final LeafSheet sheet;

  /// Lines stay as thin as elsewhere when a drawing is made smaller.
  final double scale;

  Color get ink => sheet.ink;
  Color get paper => sheet.paper;

  /// The same ink for a drawing at another size.
  SlippedInk scaled(double by);

  /// What a colour turns into on this sheet.
  Color tone(Color color) => color;

  @override
  void fill(Path path, Color color, [double width = 1.45]) {
    tint(path.shift(const Offset(1.4, 1.2) / scale), color);
    thin(path, width);
  }

  /// Colour without a line around it.
  void tint(Path path, Color color) =>
      canvas.drawPath(path, Paint()..color = tone(color));

  @override
  void line(Path path, Color color, [double width = 3]) {
    if (width * scale < 3.1) {
      canvas.drawPath(path, pen(ink, min(width, 1.5 / scale)));
    } else {
      canvas
        ..drawPath(path, pen(ink, width + .8 / scale))
        ..drawPath(path, pen(tone(color), width - 1.8 / scale));
    }
  }

  void thin(Path path, [double width = .8]) =>
      canvas.drawPath(path, pen(ink, width / scale));

  /// A smaller drawing as part of this one.
  void sticker(
    void Function(StickerInk ink) draw,
    double x,
    double y, [
    double size = 1,
    double angle = 0,
  ]) {
    canvas
      ..save()
      ..translate(x, y)
      ..rotate(angle)
      ..scale(size);
    draw(scaled(size));
    canvas.restore();
  }
}
