import 'package:flutter/widgets.dart';

import 'package:dayleaf/shared/language.dart';

/// The hands of the app. Each is a pair, one with Latin and one with Arabic
/// letters. The language decides which of them leads, and the other fills in, so
/// both can stand in one line.
enum Lettering {
  /// Printed on pages and used for titles.
  title('Instrument Serif', 'Aref Ruqaa', 1.12),

  /// What the user writes.
  hand('Caveat Brush', 'Marhey', .84),

  /// Buttons and small text.
  plain('Nunito', 'Baloo Bhaijaan 2', 1.06),

  /// Loud words on a page. One font has both kinds of letters.
  poster('Lalezar', 'Lalezar', 1);

  const Lettering(this._latin, this._arabic, this._arabicSize);

  final String _latin;
  final String _arabic;

  /// Arabic letters of the same size look smaller or larger than Latin ones.
  final double _arabicSize;

  String family(Language language) => language.isArabic ? _arabic : _latin;
  List<String> partner(Language language) => [
    language.isArabic ? _latin : _arabic,
  ];

  /// Arabic has no italic, and its joined letters cannot be spaced.
  TextStyle style(
    Language language,
    double size, {
    Color? color,
    double? height,
    double spacing = 0,
    bool italic = false,
    int? weight,
  }) => TextStyle(
    fontFamily: family(language),
    fontFamilyFallback: partner(language),
    fontStyle: italic && !language.isArabic
        ? FontStyle.italic
        : FontStyle.normal,
    fontSize: size * (language.isArabic ? _arabicSize : 1),
    letterSpacing: language.isArabic ? 0 : spacing,
    height: height,
    color: color,
    fontVariations: [
      if (weight != null) FontVariation.weight(weight.toDouble()),
    ],
  );
}
