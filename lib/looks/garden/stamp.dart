import 'dart:math';

import 'package:flutter/painting.dart';

import 'package:dayleaf/looks/garden/icons.dart';
import 'package:dayleaf/shared/cute_icon.dart';

/// The smiling leaf in a green rosette.
void paintLeafStamp(Canvas canvas, double press) {
  final ink = const Color(0xFF41703A).withValues(alpha: min(1, press * 1.4));
  final paper = const Color(0xFFF4F8EC).withValues(alpha: min(1, press * 1.4));
  final edgeOf = Path();
  const scallops = 16;
  for (var i = 0; i < scallops; i++) {
    edgeOf.addOval(
      Rect.fromCircle(
        center: Offset.fromDirection(i * 2 * pi / scallops, 26),
        radius: 5,
      ),
    );
  }
  edgeOf
    ..fillType = PathFillType.nonZero
    ..addOval(Rect.fromCircle(center: Offset.zero, radius: 27));
  canvas
    ..drawPath(
      edgeOf.shift(const Offset(0, 1.4)),
      Paint()..color = const Color(0x261D2A24),
    )
    ..drawPath(edgeOf, Paint()..color = ink)
    ..drawCircle(Offset.zero, 25.5, Paint()..color = paper);
  if (press > .03) CuteIcon.leaf.paint(canvas, 39, gardenIcons);
}
