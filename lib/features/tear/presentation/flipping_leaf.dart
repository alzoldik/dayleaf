import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'package:dayleaf/features/tear/logic/leaf_flip.dart';

/// The back of the page is printed below its front, on a strip this high.
const backStrip = 12.0;

/// Draws a page that turns over the cloth. [image] has the page and, under it,
/// [backStrip] of its back.
void paintFlippingLeaf(
  Canvas canvas,
  ui.Image image,
  Size size,
  LeafFlip flip,
) {
  if (flip.t >= 1) return;
  final (:points, :turns) = flip.place(size);
  const across = LeafFlip.across;
  const down = LeafFlip.down;
  const cells = across * down;
  final positions = Float32List(cells * 8);
  final texture = Float32List(cells * 8);
  final colors = Int32List(cells * 4);
  final corners = Uint16List(cells * 6);
  final scale = image.height / (size.height + backStrip);
  final alpha = (flip.opacity * 255).round() << 24;

  var at = 0;
  var corner = 0;
  // From the cloth down, so what is nearer to the eye comes later.
  for (var y = 0; y < down; y++) {
    for (var x = 0; x < across; x++) {
      final first = y * (across + 1) + x;
      final four = [first, first + 1, first + across + 1, first + across + 2];
      final back = four.fold(0.0, (sum, i) => sum + turns[i]) / 4 > pi / 2;
      for (var i = 0; i < 4; i++) {
        final point = points[four[i]];
        positions[at * 2] = point.dx;
        positions[at * 2 + 1] = point.dy;
        texture[at * 2] = (x + i % 2) / across * size.width * scale;
        texture[at * 2 + 1] = back
            ? (size.height + backStrip / 2) * scale
            : (y + i ~/ 2) / down * size.height * scale;
        final turn = turns[four[i]];
        final light = back ? .8 + .16 * -cos(turn) : 1 - .2 * sin(turn);
        final value = (255 * light.clamp(0.0, 1.0)).round();
        colors[at] = alpha | value << 16 | value << 8 | value;
        at++;
      }
      for (final i in const [0, 1, 2, 1, 3, 2]) {
        corners[corner++] = at - 4 + i;
      }
    }
  }

  final edge = Path()
    ..addPolygon([
      for (var x = 0; x <= across; x++) points[x],
      for (var y = 1; y <= down; y++) points[y * (across + 1) + across],
      for (var x = across - 1; x >= 0; x--) points[down * (across + 1) + x],
      for (var y = down - 1; y > 0; y--) points[y * (across + 1)],
    ], true);
  final height = sin(min(flip.t * 1.4, 1) * pi);
  canvas
    ..drawPath(
      edge.shift(Offset(0, 5 + 16 * height)),
      Paint()
        ..color = const Color(0xFF1D2A24)
            .withValues(alpha: .2 * height * flip.opacity)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 5 + 9 * height),
    )
    ..drawVertices(
      ui.Vertices.raw(
        ui.VertexMode.triangles,
        positions,
        textureCoordinates: texture,
        colors: colors,
        indices: corners,
      ),
      BlendMode.modulate,
      Paint()
        ..shader = ui.ImageShader(
          image,
          TileMode.clamp,
          TileMode.clamp,
          _identity,
          filterQuality: FilterQuality.medium,
        ),
    );
}

final _identity = Float64List.fromList([
  1, 0, 0, 0, //
  0, 1, 0, 0,
  0, 0, 1, 0,
  0, 0, 0, 1,
]);
