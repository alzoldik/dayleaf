import 'package:flutter/painting.dart';

import 'package:dayleaf/shared/language.dart';

/// A font, and how it has to be set to fit in with the others.
class Face {
  const Face(
    this.family, {
    this.size = 1,
    this.hasItalic = false,
    this.weight,
    this.lighter = 0,
    this.digits,
    this.hang = 0,
    this.middle = .3,
  });

  final String family;

  /// Letters of the same size look smaller or larger than those of others.
  final double size;
  final bool hasItalic;

  /// For a font that is always as bold as this.
  final int? weight;

  /// For a font that looks bolder than others of the same weight.
  final int lighter;

  /// A font for the Latin digits, when its own cannot be told apart.
  final String? digits;

  /// How far its letters reach below their line, for each unit of their size.
  final double hang;

  /// How high the middle of its digits is above their line, for each unit too.
  final double middle;

  List<String> get families => [?digits, family];

  double? _weightFor(int? asked) {
    if (weight case final weight?) return weight.toDouble();
    if (lighter == 0) return asked?.toDouble();
    return ((asked ?? 500) - lighter).clamp(400, 700).toDouble();
  }
}

/// The hands of the app. Each is a pair, one with Latin and one with Arabic
/// letters. The language decides which of them leads, and the other fills in, so
/// both can stand in one line.
class Lettering {
  const Lettering(this.latin, this.arabic);

  /// An elegant print, and a pen of the bazaar.
  static const serif = Lettering(
    Face('Instrument Serif', hasItalic: true, middle: .37),
    Face('Aref Ruqaa', size: 1.12, middle: .33),
  );

  /// Written with a soft brush.
  static const brush = Lettering(
    Face('Caveat Brush'),
    Face('Marhey', size: .84),
  );

  /// Friendly small print.
  static const round = Lettering(
    Face('Nunito'),
    Face('Baloo Bhaijaan 2', size: 1.06),
  );

  /// Loud words on a page. One font has both kinds of letters, as have the next.
  static const poster = Lettering(Face('Lalezar'), Face('Lalezar'));

  /// Cut with a sword.
  static const gothic = Lettering(
    Face('Blaka', size: 1.06, digits: 'Rakkas Digits', middle: .36),
    Face('Blaka', size: 1.12, digits: 'Rakkas Digits'),
  );

  /// Stencilled on a crate.
  static const heavy = Lettering(
    Face('Changa', size: .94, weight: 800),
    Face('Changa', size: .94, weight: 800),
  );

  /// From the posters of old films.
  static const press = Lettering(
    Face('Rakkas', size: 1.04, middle: .35),
    Face('Rakkas', size: 1.04),
  );

  /// The pen that marks boxes, and the small print on them.
  static const marker = Lettering(
    Face('Changa', size: .84, weight: 700),
    Face('Changa', size: .84, weight: 700),
  );
  static const steel = Lettering(
    Face('Changa', size: .94, lighter: 100),
    Face('Changa', size: .94, lighter: 100),
  );

  /// A reed pen, and the small print of a newspaper.
  static const reed = Lettering(
    Face('Caveat Brush'),
    Face('Aref Ruqaa', size: .92, hang: .14),
  );
  static const news = Lettering(
    Face('Nunito'),
    Face('Changa', size: .94, lighter: 100),
  );

  final Face latin;
  final Face arabic;

  Face _lead(Language language) => language.isArabic ? arabic : latin;

  String family(Language language) => _lead(language).families.first;
  List<String> partner(Language language) => [
    ..._lead(language).families.skip(1),
    ...(language.isArabic ? latin : arabic).families,
  ];

  /// The room to leave below a line, before another one.
  double roomBelow(Language language, double size) =>
      size * _lead(language).hang;

  /// From the middle of digits down to their line.
  double digitsDrop(Language language, double size) =>
      size * _lead(language).middle;

  /// Arabic has no italic, and its joined letters cannot be spaced.
  TextStyle style(
    Language language,
    double size, {
    Color? color,
    double? height,
    double spacing = 0,
    bool italic = false,
    int? weight,
  }) {
    final face = _lead(language);
    return TextStyle(
      fontFamily: family(language),
      fontFamilyFallback: partner(language),
      fontStyle: italic && face.hasItalic ? FontStyle.italic : FontStyle.normal,
      fontSize: size * face.size,
      letterSpacing: language.isArabic ? 0 : spacing,
      height: height,
      color: color,
      fontVariations: [
        if (face._weightFor(weight) case final weight?)
          FontVariation.weight(weight),
      ],
    );
  }
}
