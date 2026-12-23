import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'package:dayleaf/looks/look_kit.dart';

const bindingHeight = 24.0;

/// The pages below, which show as thin edges.
void paintLeafStack(
  Canvas canvas,
  Size leaf,
  int left,
  ui.Image Function(int below) imageOf,
  LookKit kit,
) {
  final shadow = kit.colors.shadow;
  final shape = RRect.fromRectAndCorners(
    Offset.zero & leaf,
    bottomLeft: const Radius.circular(11),
    bottomRight: const Radius.circular(11),
  );
  canvas.drawRRect(
    shape.shift(const Offset(0, 14)).deflate(6),
    Paint()
      ..color = shadow.withAlpha(0x33)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
  );
  for (var i = left; i > 0; i--) {
    final inset = i * 3.5;
    canvas
      ..save()
      ..translate(inset, i * 3.6)
      ..scale(1 - inset * 2 / leaf.width, 1);
    final image = imageOf(i);
    canvas
      ..clipRect(
        Rect.fromLTRB(0, leaf.height - 22, leaf.width, leaf.height + 1),
      )
      ..drawImageRect(
        image,
        Rect.fromLTWH(
          0,
          0,
          image.width.toDouble(),
          image.width / leaf.aspectRatio,
        ),
        Offset.zero & leaf,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(
            shadow.withValues(alpha: .05 + i * .035),
            BlendMode.srcATop,
          ),
      );
    if (kit.leafEdge case final edge?) {
      canvas.drawRRect(
        shape.deflate(.6),
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }
    canvas.restore();
  }
}
