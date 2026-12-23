import 'dart:math';
import 'dart:ui';

/// One page on its way between two views: it leans into the turn, passes its
/// place a little and comes back, as something light would.
class LeafFlight {
  const LeafFlight({
    required this.day,
    required this.from,
    required this.to,
    this.delay = 0,
  });

  final DateTime day;
  final Rect from;
  final Rect to;

  /// Seconds after the first page sets off.
  final double delay;

  /// Seconds until a page lies still.
  static const settling = .6;

  /// Whether the page changes from large to small, or the other way.
  bool get resizes => (from.width - to.width).abs() > 120;

  ({Rect rect, double angle, double lift}) at(double seconds) {
    final time = seconds - delay;
    if (time <= 0) return (rect: from, angle: 0, lift: 0);
    if (time >= settling) return (rect: to, angle: 0, lift: 0);
    final way = springAt(time);
    // Highest in the middle of the way, and flat before it stops moving.
    final air = sin(pi * (time / .4).clamp(0.0, 1.0));
    final path = to.center - from.center;
    final bow = min(path.distance * .12, 46.0) * air * (1 - way.clamp(0, 1));
    final width = lerpDouble(from.width, to.width, way)!;
    return (
      rect: Rect.fromCenter(
        center: Offset.lerp(from.center, to.center, way)! + Offset(0, -bow),
        width: width,
        height: width * to.height / to.width,
      ),
      angle:
          (path.dx / 420).clamp(-1.0, 1.0) * .16 * air +
          (day.day.isEven ? .05 : -.05) * air * (1 - way.clamp(0.0, 1.0)),
      lift: air,
    );
  }

  /// A spring that gets to 1, goes 3% past it and settles.
  static double springAt(double time) {
    const speed = 15.0;
    const damping = .74;
    final swing = speed * sqrt(1 - damping * damping);
    return 1 -
        exp(-damping * speed * time) *
            (cos(swing * time) + damping * speed / swing * sin(swing * time));
  }
}
