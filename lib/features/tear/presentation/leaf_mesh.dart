import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'package:dayleaf/features/tear/logic/leaf_pose.dart';

const _across = 14;
const _down = 14;

final Uint16List _triangles = () {
  final result = Uint16List(_across * _down * 6);
  var at = 0;
  for (var y = 0; y < _down; y++) {
    for (var x = 0; x < _across; x++) {
      final a = y * (_across + 1) + x;
      final c = a + _across + 1;
      for (final corner in [a, a + 1, c, a + 1, c + 1, c]) {
        result[at++] = corner;
      }
    }
  }
  return result;
}();

/// Draws a picture of a page as bent paper, with its shadow.
void paintBentLeaf(
  Canvas canvas,
  ui.Image image,
  Size size,
  LeafPose pose, {
  required Color shadow,
  double opacity = 1,
}) {
  const count = (_across + 1) * (_down + 1);
  final positions = Float32List(count * 2);
  final texture = Float32List(count * 2);
  final colors = Int32List(count);
  final edge = <Offset>[];

  var at = 0;
  for (var y = 0; y <= _down; y++) {
    for (var x = 0; x <= _across; x++) {
      final u = x / _across;
      final v = y / _down;
      final point = pose.place(u, v, size);
      positions[at * 2] = point.dx;
      positions[at * 2 + 1] = point.dy;
      texture[at * 2] = u * image.width;
      texture[at * 2 + 1] = v * image.height;
      final light = (255 * pose.light(u, v, size)).round();
      colors[at] = 0xFF000000 | light << 16 | light << 8 | light;
      at++;
    }
  }
  for (var i = 0; i <= _across; i++) {
    edge.add(pose.place(i / _across, 0, size));
  }
  for (var i = 0; i <= _down; i++) {
    edge.add(pose.place(1, i / _down, size));
  }
  for (var i = _across; i >= 0; i--) {
    edge.add(pose.place(i / _across, 1, size));
  }
  for (var i = _down; i >= 0; i--) {
    edge.add(pose.place(0, i / _down, size));
  }

  final height = (pose.pull.distance / 60).clamp(0.0, 1.0);
  canvas
    ..drawPath(
      (Path()..addPolygon(edge, true)).shift(Offset(0, 3 + 12 * height)),
      Paint()
        ..color = shadow.withValues(alpha: .16 * opacity)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 + 10 * height),
    )
    ..drawVertices(
      ui.Vertices.raw(
        ui.VertexMode.triangles,
        positions,
        textureCoordinates: texture,
        colors: colors,
        indices: _triangles,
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
