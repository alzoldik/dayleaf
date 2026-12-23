import 'dart:math';
import 'dart:ui';

/// Where the page and what belongs under it go. The day, the editor and the
/// layout step share this, so the page stays in place between them.
class PadLayout {
  factory PadLayout(
    Size screen, {
    required double top,
    required double bottom,
    bool fromRight = false,
  }) {
    final height = screen.height - top - bottom;
    final wide = screen.width > screen.height * 1.05;
    if (wide) {
      final width = min(min(screen.width * .46, 460), (height - 12) / _ratio);
      final edge = max(24.0, screen.width * .27 - width / 2);
      final padTop = top + max(0, (height - width * _ratio) / 2);
      final start = edge + width + 36;
      final end = min(screen.width - 24, start + 460);
      // The page comes first in the direction of reading.
      return fromRight
          ? PadLayout._(
              Rect.fromLTWH(
                screen.width - edge - width,
                padTop,
                width.toDouble(),
                width * _ratio,
              ),
              Rect.fromLTRB(
                screen.width - end,
                top,
                screen.width - start,
                screen.height,
              ),
            )
          : PadLayout._(
              Rect.fromLTWH(edge, padTop, width.toDouble(), width * _ratio),
              Rect.fromLTRB(start, top, end, screen.height),
            );
    }
    final width = min(min(screen.width - 36, 460), height * .54 / _ratio);
    final pad = Rect.fromLTWH(
      (screen.width - width) / 2,
      top + 8,
      width.toDouble(),
      width * _ratio,
    );
    final side = max(18.0, (screen.width - 500) / 2);
    return PadLayout._(
      pad,
      Rect.fromLTRB(side, pad.bottom + 12, screen.width - side, screen.height),
    );
  }

  const PadLayout._(this.pad, this.below);

  /// Height of the pad for a width of 1: page, cloth and the edges below.
  static const _ratio = (316 + 24 + 14) / 340;

  final Rect pad;
  final Rect below;

  double get scale => pad.width / 340;

  /// The page itself, without the cloth.
  Rect get leaf =>
      Rect.fromLTWH(pad.left, pad.top + 24 * scale, pad.width, 316 * scale);
}
