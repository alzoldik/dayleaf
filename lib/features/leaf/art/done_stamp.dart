import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';

import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/looks/looks.dart';
import 'package:dayleaf/shared/language.dart';

/// What a page gets when everything on it is done. It stands in the lower
/// corner across from the weather. On small pages it is larger, or nobody would
/// see it.
void paintDoneStamp(
  Canvas canvas,
  Size leaf, {
  required Look look,
  required Language language,
  bool small = false,
  double press = 1,
}) {
  final radius = small ? 60.0 : 29.0;
  final edge = radius + (small ? 10 : 16);
  final down = Curves.easeInCubic.transform(press);
  final onLeft = language.isArabic;
  canvas
    ..save()
    ..translate(
      onLeft ? edge : leaf.width - edge,
      leaf.height - edge + (small ? 2 : 0),
    )
    ..rotate(onLeft ? -.16 : .16)
    ..scale((2 - down) * radius / 29);
  look.kit.paintStamp(canvas, language, down);
  canvas.restore();
}
