import 'dart:ui';

import 'package:dayleaf/shared/language.dart';

enum LeafColor {
  rice(0xFFF8F6F0),
  petal(0xFFF3DFDA),
  mist(0xFFDAE6EC),
  moss(0xFFD6DFCC),
  butter(0xFFF7E9BE),
  lilac(0xFFE4DDEE),
  night(0xFF22352D);

  const LeafColor(this.value);

  final int value;

  bool get isDark => this == night;
}

enum LeafPaper { plain, ruled, dotted, squared }

/// The printed parts of a page, each with its number of ways to be written.
enum LeafPart {
  number(2),
  weekday(2),
  month(3),
  year(2),
  weather(1),
  sunrise(1),
  sunset(1),
  art(1);

  const LeafPart(this.variants);

  final int variants;
}

class PartStyle {
  const PartStyle(this.center, {this.variant = 0, this.visible = true});

  final Offset center;
  final int variant;
  final bool visible;

  PartStyle copyWith({Offset? center, int? variant, bool? visible}) =>
      PartStyle(
        center ?? this.center,
        variant: variant ?? this.variant,
        visible: visible ?? this.visible,
      );
}

/// The width of a page, in the units of its parts.
const _width = 340.0;

/// As printed in a language that is read from the left. One that is read from
/// the right has them the other way round.
const defaultParts = {
  LeafPart.number: PartStyle(Offset(170, 146)),
  LeafPart.weekday: PartStyle(Offset(170, 48)),
  LeafPart.month: PartStyle(Offset(143, 224)),
  LeafPart.year: PartStyle(Offset(201, 224)),
  LeafPart.weather: PartStyle(Offset(62, 288)),
  LeafPart.sunrise: PartStyle(Offset(36, 44)),
  LeafPart.sunset: PartStyle(Offset(304, 44)),
  LeafPart.art: PartStyle(Offset(170, 158)),
};

/// How every page looks.
class LeafStyle {
  const LeafStyle({
    this.color = LeafColor.rice,
    this.paper = LeafPaper.plain,
    this.parts = defaultParts,
    this.language = Language.english,
  });

  factory LeafStyle.fromJson(Map<String, dynamic> json) {
    final parts = json['parts'] as Map<String, dynamic>;
    return LeafStyle(
      color: LeafColor.values.byName(json['color'] as String),
      paper: LeafPaper.values.byName(json['paper'] as String),
      parts: {
        for (final part in LeafPart.values)
          part: switch (parts[part.name]) {
            {
              'x': final num x,
              'y': final num y,
              'variant': final int variant,
              'visible': final bool visible,
            } =>
              PartStyle(
                Offset(x.toDouble(), y.toDouble()),
                variant: variant % part.variants,
                visible: visible,
              ),
            _ => defaultParts[part]!,
          },
      },
    );
  }

  final LeafColor color;
  final LeafPaper paper;
  final Map<LeafPart, PartStyle> parts;

  /// What the pages are printed in. Follows the app, so it is not saved.
  final Language language;

  /// A part that was never moved is where its language has it.
  PartStyle operator [](LeafPart part) {
    final own = parts[part]!;
    final home = defaultParts[part]!.center;
    return language.isArabic && own.center == home
        ? own.copyWith(center: Offset(_width - home.dx, home.dy))
        : own;
  }

  LeafStyle copyWith({
    LeafColor? color,
    LeafPaper? paper,
    Map<LeafPart, PartStyle>? parts,
    Language? language,
  }) => LeafStyle(
    color: color ?? this.color,
    paper: paper ?? this.paper,
    parts: parts ?? this.parts,
    language: language ?? this.language,
  );

  LeafStyle withPart(LeafPart part, PartStyle style) {
    // One that is hidden or rewritten in its place is still where it was.
    final stays = style.center == this[part].center;
    return copyWith(
      parts: {
        ...parts,
        part: stays ? style.copyWith(center: parts[part]!.center) : style,
      },
    );
  }

  LeafStyle withDefaultParts() => copyWith(parts: defaultParts);

  /// The same style when nothing changes, because pages are kept by it.
  LeafStyle inLanguage(Language language) =>
      language == this.language ? this : copyWith(language: language);

  Map<String, dynamic> toJson() => {
    'color': color.name,
    'paper': paper.name,
    'parts': {
      for (final MapEntry(key: part, value: style) in parts.entries)
        part.name: {
          'x': style.center.dx,
          'y': style.center.dy,
          'variant': style.variant,
          'visible': style.visible,
        },
    },
  };
}
