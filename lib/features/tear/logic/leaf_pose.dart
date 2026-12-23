import 'dart:math';
import 'dart:ui';

/// How a page is bent and where it is, while it hangs, tears or falls.
class LeafPose {
  const LeafPose({
    this.pull = Offset.zero,
    this.rip = 0,
    this.fromLeft = true,
    this.free = 0,
    this.turn = 0,
    this.roll = 0,
  });

  /// How far the finger, or the fall, has carried the page.
  final Offset pull;

  /// The torn part of the row of holes, from 0 to 1.
  final double rip;

  /// The side where the tear started.
  final bool fromLeft;

  /// 0 while the page is held by its holes and 1 when it moves as a whole.
  final double free;

  /// Turned flat, in radians.
  final double turn;

  /// Turned around its upright middle, in radians.
  final double roll;

  bool get isAtRest => pull == Offset.zero && rip == 0 && free == 0;

  /// How strongly a point follows the finger. Holes that are not torn yet stay.
  double follow(double u, double v, Size size) {
    final side = fromLeft ? u : 1 - u;
    final torn = max(0.0, rip - side) * size.width;
    final away = Offset(torn, v * size.height).distance / size.height;
    return pow(min(away, 1.15), 1.35).toDouble();
  }

  /// Where the point at [u], [v] of the page is, both from 0 to 1.
  Offset place(double u, double v, Size size) {
    final flat = Offset(u * size.width, v * size.height);
    final held = _heldPull * follow(u, v, size);
    final center = size.center(Offset.zero);
    final away = flat - center;
    // A loose page also bends a little along its length.
    final sag = sin(v * pi) * roll * 14;
    final across = away.dx * cos(roll);
    final loose =
        center +
        pull +
        Offset(
          across * cos(turn) - (away.dy + sag) * sin(turn),
          across * sin(turn) + (away.dy + sag) * cos(turn),
        );
    return Offset.lerp(flat + held, loose, free)!;
  }

  /// Light on the paper at a point: 1 is flat, less is turned away.
  double light(double u, double v, Size size) {
    final amount = follow(u, v, size).clamp(0.0, 1.0);
    final bend = 4 * amount * (1 - amount);
    final strain = min(_heldPull.distance / 110, 1.0);
    final held = 1 - .2 * bend * strain;
    final loose = 1 - .16 * roll.abs() - .07 * sin(roll) * (u - .5);
    return lerpDouble(held, loose, free)!.clamp(0.0, 1.0);
  }

  /// Paper does not stretch, so a held page gives way less than the finger moves.
  Offset get _heldPull {
    final distance = pull.distance;
    if (distance == 0) return Offset.zero;
    final give = 30 + 80 * rip;
    return pull / distance * (give * (1 - exp(-distance / give)));
  }
}
