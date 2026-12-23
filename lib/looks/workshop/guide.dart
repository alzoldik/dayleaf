import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/workshop/shapes.dart';

const _blue = Color(0xFF2F70A8);
const _blueLight = Color(0xFF4B8DC4);
const _blueShade = Color(0xFF1B4366);
const _line = Color(0xFFD6E9F5);

// The corners of a plane folded from one sheet, its nose at the upper right.
const _nose = Offset(37, -31);
const _tail = Offset(-13, 9);
const _keel = Offset(-11, 31);
const _root = Offset(-1, 17);

/// A paper plane, folded from a blueprint. Its wings bend with the wind.
void paintPaperPlane(
  Canvas canvas,
  double width,
  double seconds,
  double flying,
) {
  final calm = 1.2 * sin(seconds * 2.4);
  final bend = calm + (3.4 * sin(seconds * 13) - calm) * flying;
  final left = Offset(-39, -5 + bend), right = Offset(17, 33 - bend);

  Path facet(List<Offset> corners) => Path()..addPolygon(corners, true);
  final upper = facet([_nose, left, _tail]);
  final lower = facet([_nose, _root, right]);
  final inside = facet([_nose, _tail, _keel]);
  final keel = facet([_nose, _keel, _root]);
  final all = [upper, lower, inside, keel];

  canvas
    ..save()
    ..scale(width / 80);
  for (final path in all) {
    canvas.drawPath(path, pen(chalk, 5.4));
  }
  canvas
    ..drawPath(inside, fill(_blueShade))
    ..drawPath(keel, fill(const Color(0xFF245682)))
    ..drawPath(upper, fill(_blueLight))
    ..drawPath(lower, fill(_blue));

  // The plan that is still on the paper runs along with each wing.
  void print(Offset tip, Offset root, Path wing) {
    final net = Path();
    void rule(Offset a, Offset b) => net
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy);
    for (var t = .16; t < 1; t += .16) {
      rule(Offset.lerp(tip, _nose, t)!, Offset.lerp(root, _nose, t)!);
      rule(_nose, Offset.lerp(tip, root, t)!);
    }
    canvas
      ..save()
      ..clipPath(wing)
      ..drawPath(net, pen(_line.withValues(alpha: .34), .7))
      ..restore();
  }

  print(left, _tail, upper);
  print(right, _root, lower);
  final stripe = Offset.lerp(left, _nose, .2)!;
  canvas
    // A stripe across the wing.
    ..drawPath(
      facet([
        stripe,
        Offset.lerp(left, _nose, .34)!,
        Offset.lerp(_tail, _nose, .34)!,
        Offset.lerp(_tail, _nose, .2)!,
      ]),
      fill(orange),
    )
    ..drawPath(
      facet([
        Offset.lerp(right, _nose, .2)!,
        Offset.lerp(right, _nose, .34)!,
        Offset.lerp(_root, _nose, .34)!,
        Offset.lerp(_root, _nose, .2)!,
      ]),
      fill(const Color(0xFFCB4E12)),
    );
  for (final path in all) {
    canvas.drawPath(path, pen(iron, 1.7));
  }
  canvas.restore();
}
