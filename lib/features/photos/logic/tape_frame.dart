import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/photos/logic/sticker_press.dart';

/// The window of the tape cutter over a photo.
class TapeFrame {
  const TapeFrame(this.center, this.width, [this.angle = 0]);

  final Offset center;
  final double width;
  final double angle;

  Size get size => Size(width, width / tapePixels.aspectRatio);

  List<Offset> get corners => [
    for (final (x, y) in const [(-1, -1), (1, -1), (1, 1), (-1, 1)])
      center +
          Offset(
            x * size.width / 2 * cos(angle) - y * size.height / 2 * sin(angle),
            x * size.width / 2 * sin(angle) + y * size.height / 2 * cos(angle),
          ),
  ];

  /// Moved, sized and turned, but never past the edge of the photo, where the
  /// tape would have holes.
  TapeFrame changed(
    Rect photo, {
    Offset move = Offset.zero,
    double scale = 1,
    double turn = 0,
  }) {
    var next = TapeFrame(
      center + move,
      (width * scale).clamp(70.0, photo.longestSide),
      angle + turn,
    );
    var bounds = next._bounds;
    if (bounds.width > photo.width || bounds.height > photo.height) {
      final fit = min(photo.width / bounds.width, photo.height / bounds.height);
      next = TapeFrame(next.center, next.width * fit * .999, next.angle);
      bounds = next._bounds;
    }
    final back = Offset(
      max(0, photo.left - bounds.left) + min(0, photo.right - bounds.right),
      max(0, photo.top - bounds.top) + min(0, photo.bottom - bounds.bottom),
    );
    return TapeFrame(next.center + back, next.width, next.angle);
  }

  Rect get _bounds {
    final all = corners;
    return Rect.fromLTRB(
      all.map((point) => point.dx).reduce(min),
      all.map((point) => point.dy).reduce(min),
      all.map((point) => point.dx).reduce(max),
      all.map((point) => point.dy).reduce(max),
    );
  }
}

/// Where a photo lies when it fills [screen].
Rect coverRect(Size photo, Size screen) {
  final scale = max(screen.width / photo.width, screen.height / photo.height);
  return Rect.fromCenter(
    center: screen.center(Offset.zero),
    width: photo.width * scale,
    height: photo.height * scale,
  );
}
