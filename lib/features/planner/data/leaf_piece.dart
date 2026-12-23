import 'dart:ui';

/// Something stuck, written or drawn on a page. Positions use the page's own
/// units (see leafSize), so a page looks the same at any size.
sealed class LeafPiece {
  const LeafPiece();

  factory LeafPiece.fromJson(Map<String, dynamic> json) =>
      switch (json['type']) {
        'sticker' => StickerPiece(
          sticker: json['sticker'] as String,
          place: Placement.fromJson(json),
        ),
        'tape' => TapePiece(
          washi: json['washi'] as String,
          length: _number(json['length']),
          place: Placement.fromJson(json),
        ),
        'text' => TextPiece.fromJson(json),
        'stroke' => StrokePiece(
          color: json['color'] as int,
          width: _number(json['width']),
          points: _points((json['points'] as List).map(_number).toList()),
        ),
        final other => throw FormatException('Unknown piece: $other'),
      };

  Map<String, dynamic> toJson();
}

/// Where a piece is, how large and how far turned.
class Placement {
  const Placement(this.center, {this.scale = 1, this.angle = 0});

  factory Placement.fromJson(Map<String, dynamic> json) => Placement(
    Offset(_number(json['x']), _number(json['y'])),
    scale: _number(json['scale']),
    angle: _number(json['angle']),
  );

  final Offset center;
  final double scale;
  final double angle;

  Map<String, dynamic> toJson() => {
    'x': _short(center.dx),
    'y': _short(center.dy),
    'scale': _short(scale),
    'angle': _short(angle),
  };
}

/// A piece that can be picked up again.
sealed class PlacedPiece extends LeafPiece {
  const PlacedPiece({required this.place});

  final Placement place;

  PlacedPiece at(Placement place);
}

class StickerPiece extends PlacedPiece {
  const StickerPiece({required this.sticker, required super.place});

  final String sticker;

  @override
  StickerPiece at(Placement place) =>
      StickerPiece(sticker: sticker, place: place);

  @override
  Map<String, dynamic> toJson() => {
    'type': 'sticker',
    'sticker': sticker,
    ...place.toJson(),
  };
}

class TapePiece extends PlacedPiece {
  const TapePiece({
    required this.washi,
    required this.length,
    required super.place,
  });

  final String washi;
  final double length;

  @override
  TapePiece at(Placement place) =>
      TapePiece(washi: washi, length: length, place: place);

  @override
  Map<String, dynamic> toJson() => {
    'type': 'tape',
    'washi': washi,
    'length': _short(length),
    ...place.toJson(),
  };
}

/// The hands to write on a page with.
enum TextLetters { brush, serif, round, poster, gothic, heavy, press }

/// What goes around the letters.
enum TextLook { plain, outline, sticker, tape }

class TextPiece extends PlacedPiece {
  const TextPiece({
    required this.text,
    required super.place,
    this.color = 0xFFD9482B,
    this.letters = TextLetters.brush,
    this.look = TextLook.plain,
    this.edge = 0xFFFFFFFF,
    this.edgeWidth = 3,
  });

  factory TextPiece.fromJson(Map<String, dynamic> json) => TextPiece(
    text: json['text'] as String,
    color: json['color'] as int,
    letters:
        TextLetters.values.asNameMap()[json['letters']] ??
        // Pages from when there were only two.
        (json['hand'] == false ? TextLetters.serif : TextLetters.brush),
    look: TextLook.values.asNameMap()[json['look']] ?? TextLook.plain,
    edge: json['edge'] as int? ?? 0xFFFFFFFF,
    edgeWidth: (json['edgeWidth'] as num?)?.toDouble() ?? 3,
    place: Placement.fromJson(json),
  );

  final String text;
  final int color;
  final TextLetters letters;
  final TextLook look;

  /// The colour around the letters: a line, a cut edge or the tape below.
  final int edge;

  /// How far an outline goes out from the letters.
  final double edgeWidth;

  TextPiece copyWith({
    String? text,
    int? color,
    TextLetters? letters,
    TextLook? look,
    int? edge,
    double? edgeWidth,
    Placement? place,
  }) => TextPiece(
    text: text ?? this.text,
    color: color ?? this.color,
    letters: letters ?? this.letters,
    look: look ?? this.look,
    edge: edge ?? this.edge,
    edgeWidth: edgeWidth ?? this.edgeWidth,
    place: place ?? this.place,
  );

  @override
  TextPiece at(Placement place) => copyWith(place: place);

  @override
  Map<String, dynamic> toJson() => {
    'type': 'text',
    'text': text,
    'color': color,
    'letters': letters.name,
    'look': look.name,
    'edge': edge,
    'edgeWidth': edgeWidth,
    ...place.toJson(),
  };
}

class StrokePiece extends LeafPiece {
  const StrokePiece({
    required this.color,
    required this.width,
    required this.points,
  });

  final int color;
  final double width;
  final List<Offset> points;

  @override
  Map<String, dynamic> toJson() => {
    'type': 'stroke',
    'color': color,
    'width': width,
    'points': [
      for (final point in points) ...[_short(point.dx), _short(point.dy)],
    ],
  };
}

double _number(Object? value) => (value! as num).toDouble();
double _short(double value) => double.parse(value.toStringAsFixed(2));

List<Offset> _points(List<double> flat) => [
  for (var i = 0; i + 1 < flat.length; i += 2) Offset(flat[i], flat[i + 1]),
];
