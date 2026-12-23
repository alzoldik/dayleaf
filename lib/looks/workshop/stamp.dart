import 'package:flutter/painting.dart';

import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/looks/art/rubber_stamp.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

const _red = Color(0xFFD9480F);

/// The big rubber stamp of the workshop.
void paintDoneRubber(Canvas canvas, Language language, double press) =>
    paintRubber(
      canvas,
      Rect.fromCenter(center: Offset.zero, width: 92, height: 58),
      press,
      () {
        final frame = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 78, height: 36),
          const Radius.circular(6),
        );
        final word = leafText(
          language.isArabic ? 'خلصان' : 'DONE',
          Lettering.heavy.style(
            language,
            26.5,
            height: 1,
            spacing: 1,
            color: _red,
          ),
          language: language,
        );
        canvas
          ..drawRRect(frame, pen(_red, 3))
          ..drawRRect(frame.deflate(4), pen(_red, 1));
        // The letters stand high in their line, and Latin ones more so.
        final down = language.isArabic ? 1.4 : 3.6;
        word.paint(canvas, Offset(-word.width / 2, down - word.height / 2));
      },
    );
