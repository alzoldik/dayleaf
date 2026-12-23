import 'dart:typed_data';
import 'dart:ui';

import 'package:dayleaf/looks/art/slipped_ink.dart';

/// Prints as an old press did, in dots and with worn ink.
class PressInk extends SlippedInk {
  const PressInk(super.canvas, super.sheet, [super.scale]);

  @override
  PressInk scaled(double by) => PressInk(canvas, sheet, scale * by);

  @override
  Color tone(Color color) =>
      Color.lerp(paper, color, sheet.isDark ? .78 : .92)!;

  /// The screen of the press over [area]. It has the colour of the paper, so
  /// only what is printed shows it.
  void screen(Rect area) {
    final dots = <double>[];
    var isOdd = false;
    for (var y = area.top; y < area.bottom; y += 2.6) {
      for (var x = area.left + (isOdd ? 1.3 : 0); x < area.right; x += 2.6) {
        dots
          ..add(x)
          ..add(y);
      }
      isOdd = !isOdd;
    }
    canvas.drawRawPoints(
      PointMode.points,
      Float32List.fromList(dots),
      Paint()
        ..color = paper.withValues(alpha: .3)
        ..strokeWidth = 1.24
        ..strokeCap = StrokeCap.round,
    );
  }
}
