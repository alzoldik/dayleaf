import 'dart:ui';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/dracula/shapes.dart';
import 'package:dayleaf/looks/dracula/stickers.dart';

const _skin = Color(0xFFDCD8E6);
const _skinShade = Color(0xFFB4ACCB);
const _hair = Color(0xFF1C1629);
const _hairLight = Color(0xFF4A3F69);
const _cape = Color(0xFF2A2242);
const _lining = Color(0xFFC91F37);
const _shirt = Color(0xFFF7F0E4);

/// The Count himself, from his hair to his chest, 60 high around the middle.
void drawCount(StickerInk ink, {bool asleep = false}) {
  final collar = Path()
    ..moveTo(0, 34)
    ..lineTo(-26, 34)
    ..quadraticBezierTo(-24, 10, -30, -8)
    ..quadraticBezierTo(-16, -2, -8, 12)
    ..close();
  final inside = Path()
    ..moveTo(0, 34)
    ..lineTo(-18, 32)
    ..quadraticBezierTo(-19, 12, -25.6, -3)
    ..quadraticBezierTo(-14, 2, -7, 14)
    ..close();
  final head = Path()
    ..moveTo(-14.4, -17)
    ..cubicTo(-15.6, 0, -11, 8, 0, 14.6)
    ..cubicTo(11, 8, 15.6, 0, 14.4, -17)
    ..close();
  final hair = Path()
    ..moveTo(-16, -7)
    ..cubicTo(-21, -34, 21, -34, 16, -7)
    ..quadraticBezierTo(14.6, -13, 12, -17)
    ..quadraticBezierTo(5, -18, 0, -8.6)
    ..quadraticBezierTo(-5, -18, -12, -17)
    ..quadraticBezierTo(-14.6, -13, -16, -7)
    ..close();
  ink
    ..fill(both(collar), _cape)
    ..fill(both(inside), _lining)
    ..fill(lines([-9, 14, 9, 14, 6, 34, -6, 34], close: true), _shirt)
    ..fill(both(lines([0, 17, -9, 12.6, -9, 21.4], close: true)), _lining)
    ..fill(oval(0, 17, 4.6, 5), const Color(0xFF8E1324))
    // Ears that end in a point.
    ..fill(both(lines([-13, -8, -20, -15, -14, 1], close: true)), _skinShade)
    ..fill(head, _skin)
    ..fill(within(head, box(12.4, -2, 11, 36, 0)), _skinShade)
    ..fill(hair, _hair)
    ..line(curve(-11, -20, -6, -26, 2, -26), _hairLight, 1.8)
    ..line(both(curve(-10.6, -7.4, -7, -8.4, -3, -5)), _hair, 1.9);
  if (asleep) {
    ink.line(both(curve(-9.4, -2, -6.6, .6, -3.8, -2)), _hair, 1.4);
  } else {
    ink
      ..fill(both(oval(-6.4, -1.6, 6, 4.8)), const Color(0xFFFFFFFF))
      ..fill(both(oval(-6, -1.6, 3, 3.6)), _lining)
      ..fill(both(oval(-6, -1.6, 1.2, 2)), _hair);
  }
  ink
    ..line(lines([.6, 0, 2, 3.6, 0, 4]), _skinShade, 1.2)
    ..line(curve(-5, 7, 0, 9.6, 5, 7), const Color(0xFF8E1324), 1.6)
    ..fill(both(lines([-4.2, 7.6, -1.8, 8.4, -3.2, 12], close: true)), bone);
}

/// In a golden frame.
void drawPortrait(StickerInk ink) {
  final frame = oval(0, 0, 82, 100), opening = oval(0, 0, 64, 82);
  ink
    ..line(lines([-16, -46, 0, -62, 16, -46]), deepGold, 1.8)
    ..fill(oval(0, -62, 5, 5), const Color(0xFFCFC2EE))
    ..fill(frame, deepGold)
    ..fill(oval(-1, -1.6, 78, 95), gold)
    ..line(oval(0, 0, 71, 89), const Color(0xFFF2CC7B), 1.6);
  // Leaves around the frame.
  for (final (x, y, angle) in [
    (0.0, -49.0, 0.0),
    (0.0, 49.0, 3.14159),
    (-40.0, 0.0, -1.5708),
    (40.0, 0.0, 1.5708),
  ]) {
    ink.fill(
      moved(
        union([
          oval(0, -2, 9, 11),
          both(moved(oval(0, 0, 6.4, 11), const Offset(-6.6, 1), angle: -.9)),
        ]),
        Offset(x, y),
        angle: angle,
      ),
      const Color(0xFFF2CC7B),
    );
  }
  ink.fill(opening, const Color(0xFF3B4A5E));
  ink.canvas
    ..save()
    ..clipPath(opening);
  ink
    ..fill(oval(0, -10, 62, 60), const Color(0xFF4E6176))
    ..fill(oval(0, -10, 44, 44), const Color(0xFF637A8D));
  ink.canvas
    ..translate(0, 7)
    ..scale(1.02);
  drawCount(ink);
  ink.canvas.restore();
  ink.line(opening, const Color(0xFF7A5417), 1.6);
}

/// It is still too early for him.
void drawCountAsleep(StickerInk ink) {
  const wood = Color(0xFF6B3A57), side = Color(0xFF38203A);
  final outer = coffinShape(1.56), inner = coffinShape(1.36);
  // The lid leans against it.
  ink
    ..fill(moved(outer, const Offset(18, 5), angle: .13), side)
    ..line(
      moved(coffinShape(1.42), const Offset(18, 5), angle: .13),
      deepGold,
      1.6,
    )
    ..fill(outer, wood)
    ..line(outer, side, 2.4)
    ..fill(inner, const Color(0xFF8E1A2E))
    ..line(inner, gold, 1.8);
  ink.canvas
    ..save()
    ..clipPath(inner);
  final folds = Path();
  for (final x in [-26.0, -13.0, 0.0, 13.0, 26.0]) {
    folds.addPath(curve(x * .8, -56, x * 1.2, 0, x * .7, 56), Offset.zero);
  }
  ink
    ..line(folds, const Color(0xFF6B1021), 2)
    ..fill(box(0, -30, 46, 24, 9), const Color(0xFFC24A62))
    // All of him under his cape.
    ..fill(
      Path()
        ..moveTo(-24, -8)
        ..quadraticBezierTo(0, -16, 24, -8)
        ..lineTo(16, 60)
        ..lineTo(-16, 60)
        ..close(),
      _cape,
    )
    ..fill(lines([-6, -4, 6, -4, 3, 60, -3, 60], close: true), _lining);
  ink.canvas
    ..translate(0, -24)
    ..scale(.86);
  drawCount(ink, asleep: true);
  ink.canvas.restore();
  // Hands crossed on his chest.
  for (final side in [-1.0, 1.0]) {
    ink
      ..line(lines([side * 18, 8, side * -5, 16]), _cape, 9)
      ..line(lines([side * 18, 8, side * -5, 16]), _hairLight, 1)
      ..fill(
        moved(oval(0, 0, 11, 7), Offset(side * -7, 17), angle: side * -.35),
        _skin,
      );
  }
  // Z
  for (final (x, y, size) in [(33.0, -44.0, 1.0), (43.0, -58.0, 1.4)]) {
    ink.line(
      moved(lines([-3, -3, 3, -3, -3, 3, 3, 3]), Offset(x, y), scale: size),
      const Color(0xFFCFC2EE),
      1.7,
    );
  }
}
