import 'package:flutter/painting.dart';

import 'package:dayleaf/shared/language.dart';

final _cache = <(String, TextStyle, TextDirection), TextPainter>{};

/// Measured text. Kept, because a month shows the same few words many times.
TextPainter leafText(
  String text,
  TextStyle style, {
  Language language = Language.english,
}) {
  if (_cache.length > 600) _cache.clear();
  final direction = language.direction;
  return _cache[(text, style, direction)] ??= TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: direction,
    textAlign: TextAlign.center,
  )..layout();
}
