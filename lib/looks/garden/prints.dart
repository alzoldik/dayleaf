import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/looks/garden/tasks.dart';

/// The colour of a tint with its print, as on the tapes to choose from.
void paintTintPrint(
  Canvas canvas,
  Rect area,
  EventTint tint, {
  required double scale,
  required bool quiet,
}) {
  final colors = gardenTask(tint);
  final (:path, :pen) = tintPrint(tint, area, scale: scale);
  canvas
    ..drawRect(
      area,
      Paint()
        ..color = quiet
            ? colors.paper
            : Color.lerp(colors.paper, colors.ink, .1)!,
    )
    ..drawPath(
      path,
      printPaint(pen)..color = colors.ink.withValues(alpha: quiet ? .28 : .5),
    );
}

/// The print of each task tape over [area], as one path to fill, or to draw with
/// a [pen]. The same prints are on the tapes to choose from and on the tasks.
({Path path, double? pen}) tintPrint(
  EventTint tint,
  Rect area, {
  double scale = 1,
}) {
  final path = Path();
  final Rect(:left, :top, :right, :bottom, :center) = area;
  // Rows start in the middle, so the upper and lower edge look alike.
  Iterable<(double, int)> rows(double gap) sync* {
    final count = (area.height / 2 / (gap * scale)).ceil();
    for (var i = -count; i <= count; i++) {
      yield (center.dy + i * gap * scale, i);
    }
  }

  switch (tint) {
    case EventTint.leaf:
      for (final (y, row) in rows(12)) {
        final turn = row.isEven ? .7 : -.7;
        final leaf =
            (Path()..addOval(
                  Rect.fromCenter(
                    center: Offset.zero,
                    width: 8.5 * scale,
                    height: 3.6 * scale,
                  ),
                ))
                .transform(_turned(turn));
        final from = left + (row.isEven ? 5 : 10) * scale;
        for (var x = from; x < right; x += 11 * scale) {
          path.addPath(leaf, Offset(x, y));
        }
      }
      return (path: path, pen: null);
    case EventTint.sky:
      for (final (y, _) in rows(7)) {
        path.moveTo(left, y);
        for (var x = left; x < right; x += 11 * scale) {
          path.relativeQuadraticBezierTo(
            5.5 * scale,
            -6 * scale,
            11 * scale,
            0,
          );
        }
      }
      return (path: path, pen: 1.7 * scale);
    case EventTint.plum:
      var odd = false;
      for (var x = left + 4 * scale; x < right; x += 7 * scale) {
        for (final (y, _) in rows(9)) {
          path.addOval(
            Rect.fromCircle(
              center: Offset(x, y + (odd ? 4.5 * scale : 0)),
              radius: 1.7 * scale,
            ),
          );
        }
        odd = !odd;
      }
      return (path: path, pen: null);
    case EventTint.clay:
      for (var x = left + 2 * scale; x < right; x += 9 * scale) {
        path
          ..moveTo(x, top)
          ..lineTo(x, bottom);
      }
      for (final (y, _) in rows(9)) {
        path
          ..moveTo(left, y)
          ..lineTo(right, y);
      }
      return (path: path, pen: 1.7 * scale);
    case EventTint.sun:
      final slope = area.height * .8;
      for (var x = left - slope; x < right; x += 10 * scale) {
        path
          ..moveTo(x, bottom)
          ..lineTo(x + slope, top);
      }
      return (path: path, pen: 3.4 * scale);
  }
}

Paint printPaint(double? pen) => pen == null
    ? Paint()
    : (Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = pen
        ..strokeCap = StrokeCap.round);

Float64List _turned(double angle) => Float64List.fromList([
  cos(angle), sin(angle), 0, 0, //
  -sin(angle), cos(angle), 0, 0,
  0, 0, 1, 0,
  0, 0, 0, 1,
]);
