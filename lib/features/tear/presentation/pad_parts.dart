import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

const bindingHeight = 24.0;

/// The pages below, which show as thin edges.
void paintLeafStack(
  Canvas canvas,
  Size leaf,
  int left,
  ui.Image Function(int below) imageOf,
) {
  final shape = RRect.fromRectAndCorners(
    Offset.zero & leaf,
    bottomLeft: const Radius.circular(11),
    bottomRight: const Radius.circular(11),
  );
  canvas.drawRRect(
    shape.shift(const Offset(0, 14)).deflate(6),
    Paint()
      ..color = const Color(0x331D2A24)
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
            Color.fromRGBO(29, 42, 36, .05 + i * .035),
            BlendMode.srcATop,
          ),
      )
      ..restore();
  }
}

/// The strip of cloth that holds the pages, above the page itself.
void paintBinding(Canvas canvas, Size leaf) {
  final strip = RRect.fromLTRBAndCorners(
    -3,
    -bindingHeight,
    leaf.width + 3,
    1,
    topLeft: const Radius.circular(7),
    topRight: const Radius.circular(7),
    bottomLeft: const Radius.circular(2),
    bottomRight: const Radius.circular(2),
  );
  canvas
    ..drawRRect(
      strip.shift(const Offset(0, 2.5)),
      Paint()
        ..color = const Color(0x401D2A24)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    )
    ..drawRRect(strip, Paint()..color = const Color(0xFF2F5D4A));
  final weave = Paint()
    ..color = const Color(0x12FFFFFF)
    ..strokeWidth = .7;
  for (var y = -bindingHeight + 2; y < 0; y += 2.4) {
    canvas.drawLine(Offset(-3, y), Offset(leaf.width + 3, y), weave);
  }
  final stitch = Paint()
    ..color = const Color(0x80DCE7D5)
    ..strokeWidth = 1
    ..strokeCap = StrokeCap.round;
  for (var x = 6.0; x < leaf.width - 4; x += 8) {
    canvas.drawLine(Offset(x, -4.5), Offset(x + 4, -4.5), stitch);
  }
  for (final x in [leaf.width * .32, leaf.width * .68]) {
    final center = Offset(x, -14.5);
    canvas
      ..drawCircle(
        center + const Offset(0, .8),
        4.6,
        Paint()..color = const Color(0x55000000),
      )
      ..drawCircle(center, 4.4, Paint()..color = const Color(0xFFD9B36A))
      ..drawCircle(center, 1.9, Paint()..color = const Color(0xFF1F4034));
  }
}
