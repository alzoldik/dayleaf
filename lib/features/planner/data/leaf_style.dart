import 'dart:ui';

import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/shared/language.dart';

/// Which of the seven sheets of its calendar a page is. They have the names of
/// the first calendar; another one has its own sheets in the same places.
enum LeafColor { rice, petal, mist, moss, butter, lilac, night }

/// Which of the four prints of its calendar a page has.
enum LeafPaper { plain, ruled, dotted, squared }

/// The sheet and the print of a page.
typedef LeafChoice = (LeafColor, LeafPaper);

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
    this.look = Look.garden,
    this.color = LeafColor.rice,
    this.paper = LeafPaper.plain,
    this.parts = defaultParts,
    this.language = Language.english,
    this.others = const {},
  });

  factory LeafStyle.fromJson(Map<String, dynamic> json) {
    final parts = json['parts'] as Map<String, dynamic>;
    LeafChoice choice(Map<String, dynamic> json) => (
      LeafColor.values.byName(json['color'] as String),
      LeafPaper.values.byName(json['paper'] as String),
    );
    final (color, paper) = choice(json);
    return LeafStyle(
      // Missing in journals from when there was one calendar.
      look: Look.values.asNameMap()[json['look']] ?? Look.garden,
      others: {
        for (final MapEntry(key: name, value: other)
            in (json['others'] as Map<String, dynamic>? ?? const {}).entries)
          Look.values.byName(name): choice(other as Map<String, dynamic>),
      },
      color: color,
      paper: paper,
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

  final Look look;
  final LeafColor color;
  final LeafPaper paper;
  final Map<LeafPart, PartStyle> parts;

  /// What pages were in the other calendars the last time.
  final Map<Look, LeafChoice> others;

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
    look: look,
    color: color ?? this.color,
    paper: paper ?? this.paper,
    parts: parts ?? this.parts,
    language: language ?? this.language,
    others: others,
  );

  /// The same page in another calendar, on the paper it had there before.
  LeafStyle inLook(Look look) {
    if (look == this.look) return this;
    final (color, paper) =
        others[look] ?? const (LeafColor.rice, LeafPaper.plain);
    return LeafStyle(
      look: look,
      color: color,
      paper: paper,
      parts: parts,
      language: language,
      others: {...others, this.look: (this.color, this.paper)}..remove(look),
    );
  }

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
    'look': look.name,
    'color': color.name,
    'paper': paper.name,
    'others': {
      for (final MapEntry(key: look, value: (color, paper)) in others.entries)
        look.name: {'color': color.name, 'paper': paper.name},
    },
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
