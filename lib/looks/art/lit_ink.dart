import 'dart:ui';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/looks/world.dart';

/// What the hour does to the colours of things: they take on some of [shade]
/// when the sun is low, and more of it at night.
class Light {
  Light(this.hour, Hours shade)
    : _shade = shade.at(hour),
      _depth = hour < 1
          ? .2 * (1 - hour)
          : hour < 2
          ? .16 * (hour - 1)
          : .16 + .36 * (hour - 2);

  final double hour;
  final Color _shade;
  final double _depth;

  /// How much the lamps are on.
  double get lamps => ((hour - 1.7) / .9).clamp(0.0, 1.0);

  Color on(Color color) =>
      Color.lerp(color, _shade.withValues(alpha: color.a), _depth)!;

  /// The light around a lamp. Gradients cost less than a blur.
  void glow(Canvas canvas, Offset at, double radius, double alpha) {
    if (lamps == 0) return;
    const color = Color(0xFFFFD98A);
    canvas.drawCircle(
      at,
      radius,
      Paint()
        ..shader = Gradient.radial(at, radius, [
          color.withValues(alpha: alpha * lamps),
          color.withValues(alpha: 0),
        ]),
    );
  }
}

/// Draws things as they look at an hour of the day.
class LitInk extends StickerInk {
  const LitInk(super.canvas, this.light);

  final Light light;

  @override
  void fill(Path path, Color color) => super.fill(path, light.on(color));

  @override
  void line(Path path, Color color, [double width = 3]) =>
      super.line(path, light.on(color), width);
}
