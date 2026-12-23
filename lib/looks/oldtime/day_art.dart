import 'package:flutter/painting.dart';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/oldtime/house.dart';
import 'package:dayleaf/looks/oldtime/paper.dart';
import 'package:dayleaf/looks/oldtime/press_ink.dart';
import 'package:dayleaf/looks/oldtime/sayings.dart';
import 'package:dayleaf/looks/oldtime/streets.dart';
import 'package:dayleaf/shared/dates.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

/// One picture on a page. [at] and [angle] are for the left side of it.
typedef _Print = ({
  void Function(PressInk ink) draw,
  Offset at,
  double size,
  double angle,
});

_Print _print(
  void Function(PressInk ink) draw,
  double x,
  double y, [
  double size = 1,
  double angle = 0,
]) => (draw: draw, at: Offset(x, y), size: size, angle: angle);

/// Two pictures for each day, one on each side of the number.
final List<(_Print, _Print)> _prints = [
  (_print(drawTramStop, 59, 196, .72), _print(drawStreetLamp, 54, 148, .82)),
  (_print(drawEffendi, 60, 190, .8), _print(drawPocketWatch, 60, 140, .8)),
  (
    _print(drawGramophonePrint, 58, 194, .82),
    _print(drawRecord, 59, 142, .72, -.06),
  ),
  (_print(drawNile, 62, 196, .84), _print(drawPyramids, 60, 142, .68)),
  (
    _print(drawCoffeeSet, 57, 194, .86),
    _print(drawBackgammon, 58, 144, .7, .04),
  ),
  (
    _print(drawTelephonePrint, 62, 196, .8),
    _print(drawTelevisionPrint, 59, 142, .8),
  ),
  (_print(drawPrimus, 60, 192, .8), _print(drawFulPot, 62, 144, .74)),
  (_print(drawOudPrint, 57, 194, .88), _print(drawTabla, 60, 144, .82)),
  (_print(drawTypewriter, 60, 196, .76), _print(drawLetter, 58, 142, .72)),
  (_print(drawWaterJars, 60, 190, .8), _print(drawFan, 58, 144, .82)),
  (
    _print(drawRadioPrint, 59, 204, 1.04, -.05),
    _print(drawTeaPrint, 53, 152, 1.02, -.05),
  ),
  (_print(drawTaxi, 59, 204, .68), _print(drawFeast, 58, 140, .74)),
];

/// Neighbouring days never share their pictures, and after twelve days the two
/// have changed their sides.
void paintOldArt(
  Canvas canvas,
  DateTime day,
  PrintSheet sheet,
  Language language,
) {
  final number = daysBetween(DateTime(2000), day);
  final (first, second) = _prints[(number * 5) % _prints.length];
  final isTurned = (number ~/ _prints.length).isOdd;
  for (final (print, isRight) in [(first, isTurned), (second, !isTurned)]) {
    canvas
      ..save()
      ..translate(
        isRight ? leafSize.width - print.at.dx : print.at.dx,
        print.at.dy,
      )
      ..rotate(isRight ? -print.angle : print.angle)
      ..scale(print.size);
    final ink = PressInk(canvas, sheet);
    print.draw(ink);
    ink.screen(const Rect.fromLTRB(-68, -76, 68, 72));
    canvas.restore();
  }
  _saying(canvas, sayingOf(number, language), sheet, language);
}

/// Across from the weather, between two lines.
void _saying(Canvas canvas, String words, PrintSheet sheet, Language language) {
  final text = leafText(
    words,
    Lettering.serif.style(
      language,
      language.isArabic ? 13 : 14.5,
      height: 1.1,
      color: sheet.second,
      italic: true,
    ),
    language: language,
  );
  final middle = language.isArabic ? 122.0 : leafSize.width - 122;
  final rule = pen(sheet.second, .8);
  canvas
    // No print of the paper runs through the words.
    ..drawRect(
      Rect.fromLTRB(middle - 90, 264, middle + 90, 293),
      fill(sheet.paper.withValues(alpha: .84)),
    )
    ..drawLine(Offset(middle - 90, 264), Offset(middle + 90, 264), rule)
    ..drawLine(Offset(middle - 90, 293), Offset(middle + 90, 293), rule);
  text.paint(canvas, Offset(middle - text.width / 2, 278.5 - text.height / 2));
}
