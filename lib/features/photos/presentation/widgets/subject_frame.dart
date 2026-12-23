import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:dayleaf/features/photos/presentation/widgets/camera_colors.dart';

/// Where the user should hold the subject.
Rect subjectFrame(Size screen) => Rect.fromCenter(
  center: Offset(screen.width / 2, screen.height * .46),
  width: min(screen.shortestSide * .66, 380),
  height: min(screen.shortestSide * .66, 380),
);

/// Four corners around the subject.
class SubjectFramePainter extends CustomPainter {
  const SubjectFramePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final frame = subjectFrame(size);
    const arm = 30.0;
    const round = 14.0;
    final corner = Path()
      ..moveTo(0, arm)
      ..lineTo(0, round)
      ..quadraticBezierTo(0, 0, round, 0)
      ..lineTo(arm, 0);
    for (final (at, x, y) in [
      (frame.topLeft, 1.0, 1.0),
      (frame.topRight, -1.0, 1.0),
      (frame.bottomRight, -1.0, -1.0),
      (frame.bottomLeft, 1.0, -1.0),
    ]) {
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..scale(x, y);
      for (final (color, width) in const [
        (Color(0x591D2A24), 8.0),
        (cameraLight, 4.5),
      ]) {
        canvas.drawPath(
          corner,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = width,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(SubjectFramePainter old) => false;
}

/// The white edge that grows around the subject, still in its place in the
/// photo.
class SubjectEdgePainter extends CustomPainter {
  SubjectEdgePainter(this.subject, this.area, this.grow) : super(repaint: grow);

  final ui.Image subject;
  final Rect area;
  final Animation<double> grow;

  @override
  void paint(Canvas canvas, Size size) {
    final shown = grow.value.clamp(0.0, 1.0);
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = cameraDark.withValues(alpha: .42 * shown),
    );
    final source =
        Offset.zero & Size(subject.width.toDouble(), subject.height.toDouble());
    final reach = 11 * grow.value;
    final white = Paint()
      ..filterQuality = FilterQuality.low
      ..colorFilter = const ColorFilter.mode(cameraLight, BlendMode.srcIn);
    for (var i = 0; i < 24; i++) {
      canvas.drawImageRect(
        subject,
        source,
        area.shift(Offset.fromDirection(i * pi / 12, reach)),
        white,
      );
    }
    canvas.drawImageRect(
      subject,
      source,
      area,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  @override
  bool shouldRepaint(SubjectEdgePainter old) =>
      old.subject != subject || old.area != area;
}
