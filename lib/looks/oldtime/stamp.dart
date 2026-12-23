import 'dart:math';

import 'package:flutter/painting.dart';

import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/looks/art/rubber_stamp.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/shared/language.dart';

const _blue = Color(0xFF2D4F9E);

/// The round stamp that no paper was good for anything without.
void paintOfficeStamp(Canvas canvas, Language language, double press) =>
    paintRubber(
      canvas,
      Rect.fromCenter(center: Offset.zero, width: 72, height: 72),
      press,
      () {
        final stars = Path(), dashes = Path();
        for (var i = 0; i < 12; i++) {
          final at = Offset.fromDirection(i * pi / 6 - pi / 2, 22.3);
          if (i % 3 == 0) {
            stars.addPath(star(5, 4, 1.8), at);
          } else {
            dashes
              ..moveTo(at.dx, at.dy)
              ..lineTo(at.dx * 1.1, at.dy * 1.1);
          }
        }
        canvas
          ..drawCircle(Offset.zero, 30, pen(_blue, 2.4))
          ..drawCircle(Offset.zero, 26.6, pen(_blue, .9))
          ..drawCircle(Offset.zero, 18, pen(_blue, .9))
          ..drawPath(stars, fill(_blue))
          ..drawPath(dashes, pen(_blue, 2.6));
        final isArabic = language.isArabic;
        final word = leafText(
          isArabic ? 'تم' : 'Done',
          TextStyle(
            // Rakkas stacks these two letters until nobody can read them.
            fontFamily: isArabic ? 'Lalezar' : 'Rakkas',
            fontSize: isArabic ? 28 : 16,
            height: 1,
            color: _blue,
          ),
          language: language,
        );
        word.paint(
          canvas,
          Offset(-word.width / 2, -word.height / 2 - (isArabic ? 1.5 : 0)),
        );
      },
    );
