import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/photos/logic/tape_frame.dart';

/// The tape cutter that lies over the camera. What shows in its window becomes
/// the tape.
class TapeCutterPainter extends CustomPainter {
  TapeCutterPainter(this.frame, {this.tape, required this.slide})
    : super(repaint: slide);

  final TapeFrame frame;

  /// The finished tape, once it is cut.
  final ui.Image? tape;

  /// How far the tape has come out, from 0 to 1.
  final Animation<double> slide;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addPolygon(frame.corners, true),
        Paint()..color = const Color(0x8A1D2A24),
      )
      ..save()
      ..translate(frame.center.dx, frame.center.dy)
      ..rotate(frame.angle);
    final window = Rect.fromCenter(
      center: Offset.zero,
      width: frame.size.width,
      height: frame.size.height,
    );
    final body = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            window.left - 26,
            window.top - 20,
            window.right + 40,
            window.bottom + 20,
          ),
          const Radius.circular(20),
        ),
      )
      ..addRRect(RRect.fromRectAndRadius(window, const Radius.circular(3)));
    final ink = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(
        body.shift(const Offset(0, 6)),
        Paint()
          ..color = const Color(0x661D2A24)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      )
      ..drawPath(body, Paint()..color = const Color(0xFFF7B2BC))
      ..drawPath(body, ink);

    // The blade, and a small face so it belongs with the icons.
    final blade = Path()..moveTo(window.right + 12, window.top - 8);
    final teeth = (window.height + 16) / 6;
    for (var i = 0; i < 6; i++) {
      blade
        ..relativeLineTo(6, teeth / 2)
        ..relativeLineTo(-6, teeth / 2);
    }
    canvas.drawPath(blade, ink..strokeWidth = 2.4);
    final face = Offset(window.right + 28, 0);
    canvas
      ..drawCircle(
        face + const Offset(-4, -3),
        1.7,
        Paint()..color = AppColors.ink,
      )
      ..drawCircle(
        face + const Offset(4, -3),
        1.7,
        Paint()..color = AppColors.ink,
      )
      ..drawArc(
        Rect.fromCenter(center: face, width: 6, height: 6),
        .3,
        2.5,
        false,
        ink
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round,
      );
    if (tape case final tape?) _paintTape(canvas, window, tape);
    canvas.restore();
  }

  /// The window goes dark and the tape slides out past the end without a blade.
  void _paintTape(Canvas canvas, Rect window, ui.Image tape) {
    final out = slide.value;
    canvas
      ..drawRect(window, Paint()..color = const Color(0xF01D2A24))
      ..save()
      ..translate(-window.width * .62 * out, -window.height * .3 * out)
      ..rotate(-.1 * out)
      ..scale(1 + .08 * out)
      ..drawRect(
        window.shift(Offset(0, 5 * out)),
        Paint()
          ..color = const Color(0x4D1D2A24)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      )
      ..drawImageRect(
        tape,
        Offset.zero & Size(tape.width.toDouble(), tape.height.toDouble()),
        window,
        Paint()..filterQuality = FilterQuality.medium,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(TapeCutterPainter old) =>
      old.frame != frame || old.tape != tape;
}
