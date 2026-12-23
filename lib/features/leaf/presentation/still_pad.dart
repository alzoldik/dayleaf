import 'package:flutter/widgets.dart';

import 'package:dayleaf/features/leaf/leaf_painter.dart';

/// The pad as it looks at rest, for screens where pages are changed, not torn.
class StillPadPainter extends CustomPainter {
  StillPadPainter({
    required this.paintPage,
    required this.version,
    super.repaint,
  });

  /// Draws on a page of leafSize.
  final void Function(Canvas canvas) paintPage;
  final Object? version;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / leafSize.width);
    final page = RRect.fromRectAndRadius(
      Offset.zero & leafSize,
      const Radius.circular(11),
    );
    canvas.drawRRect(
      page.shift(const Offset(0, 14)).deflate(6),
      Paint()
        ..color = const Color(0x331D2A24)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    paintPage(canvas);
  }

  @override
  bool shouldRepaint(StillPadPainter old) => old.version != version;
}
