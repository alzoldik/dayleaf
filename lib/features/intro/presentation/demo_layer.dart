import 'dart:math';

import 'package:flutter/widgets.dart';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';

/// What the introduction puts on the page by itself, in this order.
final demoRing = StrokePiece(
  color: 0xFFD9482B,
  width: 6,
  points: [
    for (var i = 0; i <= 40; i++)
      Offset(
        170 + (84 + i * .16) * cos(-1.1 - i * .172),
        147 + (71 + i * .12) * sin(-1.1 - i * .172),
      ),
  ],
);
const demoSticker = StickerPiece(
  sticker: 'strawberry',
  place: Placement(Offset(286, 216), scale: 1.12, angle: .14),
);

/// On the side without the weather.
TapePiece demoTape(Language language) => TapePiece(
  washi: 'gingham',
  length: 132,
  place: language.isArabic
      ? const Placement(Offset(88, 288), angle: .05)
      : const Placement(Offset(252, 288), angle: -.05),
);

/// Pieces on their way to the page: drawn by a pencil, laid or dropped.
class DemoPainter extends CustomPainter {
  DemoPainter({
    required this.demo,
    required this.clock,
    required this.falling,
    required this.tape,
  }) : super(repaint: Listenable.merge([demo, clock]));

  /// 0 before the first line and 1 when all three are there.
  final Animation<double> demo;
  final ValueNotifier<double> clock;

  /// Stickers from the user's finger, with the second they were dropped.
  final List<(StickerPiece, double)> falling;

  final TapePiece tape;

  static const landing = .3;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / leafSize.width)
      ..save()
      ..clipPath(leafOutline);
    final t = demo.value;
    double part(double from, double to) =>
        ((t - from) / (to - from)).clamp(0.0, 1.0);
    final running = t > 0 && t < 1;
    final line = Curves.easeInOut.transform(part(.08, .42));
    if (running) {
      final drawn = max(1, (line * demoRing.points.length).round());
      if (line > 0) {
        paintPiece(
          canvas,
          StrokePiece(
            color: demoRing.color,
            width: demoRing.width,
            points: demoRing.points.sublist(0, drawn),
          ),
        );
      }
      final drop = part(.48, .62);
      if (drop > 0) _drop(canvas, demoSticker, drop);
      final laid = Curves.easeInOut.transform(part(.7, .96));
      if (laid > 0) {
        final length = 12 + (tape.length - 12) * laid;
        final place = tape.place;
        final start =
            place.center - Offset.fromDirection(place.angle, tape.length / 2);
        paintPiece(
          canvas,
          TapePiece(
            washi: tape.washi,
            length: length,
            place: Placement(
              start + Offset.fromDirection(place.angle, length / 2),
              angle: place.angle,
            ),
          ),
          lift: 1 - laid,
        );
      }
    }
    for (final (piece, start) in falling) {
      _drop(canvas, piece, ((clock.value - start) / landing).clamp(0.0, 1.0));
    }
    canvas.restore();
    if (running && t < .56) _pencil(canvas, line, part(0, .08), part(.43, .56));
  }

  void _drop(Canvas canvas, StickerPiece piece, double t) {
    final down = Curves.easeInCubic.transform(t);
    paintPiece(
      canvas,
      piece.at(
        Placement(
          piece.place.center,
          scale: piece.place.scale * (1.7 - .7 * down),
          angle: piece.place.angle + .3 * (1 - down),
        ),
      ),
      lift: 1 - down,
    );
  }

  void _pencil(Canvas canvas, double line, double enter, double leave) {
    const width = 132.0;
    final points = demoRing.points;
    final tip = points[((points.length - 1) * line).round()];
    final away =
        Curves.easeOut.transform(1 - enter) + Curves.easeIn.transform(leave);
    canvas
      ..save()
      // The tip of the icon is at its lower left.
      ..translate(
        tip.dx + width * .32 + 190 * away,
        tip.dy - width * .32 + 60 * away,
      )
      ..rotate(.05 * sin(line * 40));
    CuteIcon.pencil.paint(canvas, width);
    canvas.restore();
  }

  @override
  bool shouldRepaint(DemoPainter old) => true;
}
