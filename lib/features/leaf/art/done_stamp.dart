import 'dart:math';

import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

import 'package:dayleaf/shared/cute_icon.dart';

/// The smiling leaf a page gets when everything on it is done. It stands in the
/// lower corner across from the weather. On small pages it is larger, or nobody
/// would see it.
void paintDoneStamp(
  Canvas canvas,
  Size leaf, {
  required bool fromRight,
  bool small = false,
  double press = 1,
}) {
  final radius = small ? 60.0 : 29.0;
  final edge = radius + (small ? 10 : 16);
  final down = Curves.easeInCubic.transform(press);
  canvas
    ..save()
    ..translate(
      fromRight ? edge : leaf.width - edge,
      leaf.height - edge + (small ? 2 : 0),
    )
    ..rotate(fromRight ? -.16 : .16)
    ..scale((2 - down) * radius / 29);
  final ink = const Color(0xFF41703A).withValues(alpha: min(1, down * 1.4));
  final paper = const Color(0xFFF4F8EC).withValues(alpha: min(1, down * 1.4));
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
  if (press > .3) CuteIcon.leaf.paint(canvas, 39);
  canvas.restore();
}
