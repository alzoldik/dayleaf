import 'package:flutter/widgets.dart';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/looks/looks.dart';

/// The pad as it looks at rest, for screens where pages are changed, not torn.
class StillPadPainter extends CustomPainter {
  StillPadPainter({
    required this.look,
    required this.paintPage,
    required this.version,
    super.repaint,
  });

  final Look look;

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
        ..color = look.kit.colors.shadow.withAlpha(0x33)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    paintPage(canvas);
  }

  @override
  bool shouldRepaint(StillPadPainter old) =>
      old.version != version || old.look != look;
}
