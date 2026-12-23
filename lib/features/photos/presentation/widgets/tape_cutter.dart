import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:dayleaf/features/photos/logic/tape_frame.dart';
import 'package:dayleaf/features/photos/presentation/widgets/camera_colors.dart';
import 'package:dayleaf/shared/cute_icon.dart';

/// The tape cutter that lies over the camera. What shows in its window becomes
/// the tape.
class TapeCutterPainter extends CustomPainter {
  TapeCutterPainter(
    this.frame, {
    this.tape,
    required this.slide,
    required this.icons,
  }) : super(repaint: slide);

  final TapeFrame frame;

  /// The finished tape, once it is cut.
  final ui.Image? tape;

  /// How far the tape has come out, from 0 to 1.
  final Animation<double> slide;

  /// It belongs with these, so it has their colours and their face.
  final IconInks icons;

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
    final dark = icons.pink.computeLuminance() > .25 ? cameraDark : icons.ink;
    final ink = Paint()
      ..color = dark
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
      ..drawPath(body, Paint()..color = icons.pink)
      ..drawPath(body, ink);

    final blade = Path()..moveTo(window.right + 12, window.top - 8);
    final teeth = (window.height + 16) / 6;
    for (var i = 0; i < 6; i++) {
      blade
        ..relativeLineTo(6, teeth / 2)
        ..relativeLineTo(-6, teeth / 2);
    }
    canvas.drawPath(blade, ink..strokeWidth = 2.4);
    canvas
      ..save()
      ..translate(window.right + 28, -2);
    icons.copyWith(ink: dark).paintFace(canvas, 1.8);
    canvas.restore();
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
      old.frame != frame || old.tape != tape || old.icons != icons;
}
