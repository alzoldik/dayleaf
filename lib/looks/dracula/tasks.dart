import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/art/task_strip.dart';
import 'package:dayleaf/looks/dracula/shapes.dart';
import 'package:dayleaf/looks/look_kit.dart';

const _bone = Color(0xFFF6EDDD);

TaskColors draculaTask(EventTint tint) => switch (tint) {
  EventTint.leaf => const TaskColors(
    Color(0xFF1E362D),
    Color(0xFF93DBA8),
    _bone,
  ),
  EventTint.sky => const TaskColors(
    Color(0xFF252D49),
    Color(0xFFA3BBF2),
    _bone,
  ),
  EventTint.plum => const TaskColors(
    Color(0xFF3B2A5A),
    Color(0xFFCBADFF),
    _bone,
  ),
  EventTint.clay => const TaskColors(
    Color(0xFF591727),
    Color(0xFFFF97A1),
    _bone,
  ),
  EventTint.sun => const TaskColors(
    Color(0xFF4B3417),
    Color(0xFFFFCC6B),
    _bone,
  ),
};

/// A strip torn off by hand.
void paintTornTask(
  Canvas canvas,
  Size size,
  EventTint tint, {
  required double done,
  required bool fromRight,
}) {
  final colors = draculaTask(tint);
  final (:path, :width) = _print(
    tint,
    Offset.zero & size,
    scale: 1.25,
    fromRight: fromRight,
  );
  paintTaskStrip(
    canvas,
    size,
    _torn(size),
    paper: Color.lerp(colors.paper, const Color(0xFF1D1728), done * .5)!,
    print: () => canvas.drawPath(
      path,
      (width == null ? Paint() : pen(colors.ink, width))
        ..shader = quietBehindWords(
          size,
          colors.ink,
          fromRight: fromRight,
          fade: 1 - .45 * done,
          start: .26,
          middle: .07,
          end: .46,
        ),
    ),
  );
}

void paintCryptPrint(
  Canvas canvas,
  Rect area,
  EventTint tint, {
  required double scale,
  required bool quiet,
}) {
  final colors = draculaTask(tint);
  final (:path, :width) = _print(tint, area, scale: scale, fromRight: false);
  final ink = colors.ink.withValues(alpha: quiet ? .2 : .44);
  canvas
    ..drawRect(area, fill(colors.paper))
    ..drawPath(path, width == null ? fill(ink) : pen(ink, width));
}

Path _torn(Size size) {
  final Size(:width, :height) = size;
  final random = Random(7);
  const steps = 11;
  final path = Path()
    ..moveTo(0, 0)
    ..lineTo(width, 0);
  for (var i = 1; i <= steps; i++) {
    path.lineTo(
      i == steps ? width : width - 1 - random.nextDouble() * 6,
      height * i / steps,
    );
  }
  path.lineTo(0, height);
  for (var i = steps - 1; i >= 0; i--) {
    path.lineTo(i == 0 ? 0 : 1 + random.nextDouble() * 6, height * i / steps);
  }
  return path..close();
}

/// What a tint has on it, as one path to fill, or to draw with a line of
/// [width].
({Path path, double? width}) _print(
  EventTint tint,
  Rect area, {
  required double scale,
  required bool fromRight,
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
      for (final (y, row) in rows(15)) {
        final (:stem, :thorns) = vine(
          left - (row.isEven ? 0 : 26 * scale),
          right,
          y,
          3.4 * scale,
          wave: 26 * scale,
        );
        // The stem as a thin shape, so all of it can be filled.
        path
          ..addPath(stem, Offset.zero)
          ..addPath(thorns, Offset.zero);
      }
      return (path: path, width: 1.4 * scale);
    case EventTint.sky:
      final reach = area.shortestSide;
      final far = min(reach * 1.5, 92 * scale);
      final near = min(reach, 60 * scale);
      final ends = fromRight
          ? [(area.topLeft, 0.0, far, 7), (area.bottomRight, pi, near, 6)]
          : [
              (area.topRight, pi / 2, far, 7),
              (area.bottomLeft, -pi / 2, near, 6),
            ];
      for (final (corner, from, radius, threads) in ends) {
        path.addPath(
          webShape(
            corner,
            radius,
            from + .06,
            pi / 2 - .12,
            threads: threads,
            rings: max(3, (radius / 15 / scale).round()),
          ),
          Offset.zero,
        );
      }
      return (path: path, width: scale);
    case EventTint.plum:
      var i = 0;
      for (var x = left + 9 * scale; x < right + 9; x += 21 * scale) {
        for (final (y, row) in rows(17)) {
          final size = const [.62, .42, .52, .36][(i + row * 3) % 4];
          path.addPath(
            moved(
              batShape,
              Offset(
                x + (row.isEven ? 0 : 6 * scale),
                y + (i.isEven ? 8 : 0) * scale,
              ),
              scale: size * scale,
              angle: i.isEven ? -.16 : .2,
            ),
            Offset.zero,
          );
        }
        i++;
      }
      return (path: path, width: null);
    case EventTint.clay:
      final gap = 16 * scale, slope = area.height;
      for (var x = left - slope; x < right + slope; x += gap) {
        path
          ..moveTo(x, top)
          ..lineTo(x + slope, bottom)
          ..moveTo(x + slope, top)
          ..lineTo(x, bottom);
      }
      return (path: path, width: scale);
    case EventTint.sun:
      var i = 0;
      for (var x = left + 7 * scale; x < right + 9; x += 15 * scale) {
        for (final (y, row) in rows(15)) {
          final at = Offset(x, y + (i.isEven ? 7.5 : 0) * scale);
          path.addPath(
            (i + row).isEven
                ? moved(_flame, at, scale: scale * .5)
                : moved(star(4, 4.4, 1.2), at, scale: scale),
            Offset.zero,
          );
        }
        i++;
      }
      return (path: path, width: null);
  }
}

/// A flame with an empty heart.
final Path _flame = without(
  Path()
    ..moveTo(1, -13)
    ..cubicTo(13, -1, 9, 10, 0, 10)
    ..cubicTo(-9, 10, -11, -1, 1, -13)
    ..close(),
  Path()
    ..moveTo(.4, -3)
    ..cubicTo(5, 2, 4, 7, 0, 7)
    ..cubicTo(-4, 7, -5, 2, .4, -3)
    ..close(),
);
