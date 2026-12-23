import 'dart:math';
import 'dart:ui';

/// One touch of a watercolour brush.
class Brush {
  const Brush(this.color, this.width, this.points, {this.wash = false});

  /// Zero stands for the page's own ink, which is light on dark paper.
  final int color;
  final double width;

  /// x and y in turn.
  final List<double> points;

  /// Fills the shape inside the line with thin paint.
  final bool wash;
}

void paintBrush(Canvas canvas, Brush brush, {required Color ink}) {
  final onDark = ink.computeLuminance() > .5;
  final color = brush.color == 0
      ? ink
      : Color.lerp(Color(brush.color), ink, onDark ? .38 : 0)!;
  final points = smooth([
    for (var i = 0; i + 1 < brush.points.length; i += 2)
      Offset(brush.points[i], brush.points[i + 1]),
  ]);
  if (brush.wash) {
    canvas.drawPath(
      Path()..addPolygon(points, true),
      Paint()..color = color.withValues(alpha: .24),
    );
    if (brush.width == 0) return;
  }
  final seed = brush.points.fold(brush.width, (sum, value) => sum + value);
  // Paint gathers at the edge of a wet line, so the middle is the thinner layer.
  canvas
    ..drawPath(
      ribbon(points, brush.width, seed),
      Paint()..color = color.withValues(alpha: .62),
    )
    ..drawPath(
      ribbon(points, brush.width * .5, seed + 7),
      Paint()..color = color.withValues(alpha: .34),
    );
}

/// A line that swells and thins as a brush does.
Path ribbon(List<Offset> points, double width, double seed) {
  if (points.length < 2) {
    return Path()..addOval(
      Rect.fromCircle(
        center: points.isEmpty ? Offset.zero : points.first,
        radius: width / 2,
      ),
    );
  }
  final left = <Offset>[];
  final right = <Offset>[];
  for (var i = 0; i < points.length; i++) {
    final t = i / (points.length - 1);
    final along = points[min(i + 1, points.length - 1)] - points[max(i - 1, 0)];
    final length = max(along.distance, .001);
    final side = Offset(-along.dy, along.dx) / length;
    final pressure = .3 + .7 * pow(sin(pi * (.06 + .88 * t)), .6);
    final wobble = 1 + .16 * sin(i * .9 + seed) + .08 * sin(i * 2.3 + seed * 3);
    final half = width / 2 * pressure * wobble;
    left.add(points[i] + side * half);
    right.add(points[i] - side * half);
  }
  return Path()..addPolygon([...left, ...right.reversed], true);
}

/// More points on a soft curve through the given ones.
List<Offset> smooth(List<Offset> points, {int steps = 8}) {
  if (points.length < 3) return points;
  final result = <Offset>[];
  for (var i = 0; i < points.length - 1; i++) {
    final a = points[max(i - 1, 0)];
    final b = points[i];
    final c = points[i + 1];
    final d = points[min(i + 2, points.length - 1)];
    for (var step = 0; step < steps; step++) {
      final t = step / steps;
      final t2 = t * t;
      final t3 = t2 * t;
      result.add(
        (b * 2 +
                (c - a) * t +
                (a * 2 - b * 5 + c * 4 - d) * t2 +
                (b * 3 - a - c * 3 + d) * t3) /
            2,
      );
    }
  }
  return result..add(points.last);
}
