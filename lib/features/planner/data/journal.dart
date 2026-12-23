import 'package:dayleaf/features/photos/data/photo_art.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/shared/language.dart';

/// Everything the user keeps in the app.
class Journal {
  const Journal({
    this.events = const [],
    this.pieces = const {},
    this.style = const LeafStyle(),
    this.art = const [],
    this.introSeen = false,
    this.language,
  });

  factory Journal.fromJson(Map<String, dynamic> json) => Journal(
    events: [
      for (final event in json['events'] as List)
        DayEvent.fromJson(event as Map<String, dynamic>),
    ],
    pieces: {
      for (final MapEntry(key: day, value: pieces)
          in (json['pieces'] as Map<String, dynamic>).entries)
        day: [
          for (final piece in pieces as List)
            LeafPiece.fromJson(piece as Map<String, dynamic>),
        ],
    },
    style: LeafStyle.fromJson(json['style'] as Map<String, dynamic>),
    // Missing in journals from before photos.
    art: [
      for (final art in json['art'] as List? ?? const [])
        PhotoArt.fromJson(art as Map<String, dynamic>),
    ],
    introSeen: json['introSeen'] as bool? ?? false,
    language: Language.named(json['language'] as String?),
  );

  final List<DayEvent> events;

  /// By dayKey.
  final Map<String, List<LeafPiece>> pieces;
  final LeafStyle style;

  /// Stickers and tapes made from photos, as they show in the lists.
  final List<PhotoArt> art;

  /// Whether the introduction was shown on this device.
  final bool introSeen;

  /// Null for the language of the phone.
  final Language? language;

  Journal copyWith({
    List<DayEvent>? events,
    Map<String, List<LeafPiece>>? pieces,
    LeafStyle? style,
    List<PhotoArt>? art,
    bool? introSeen,
    Language? language,
  }) => Journal(
    events: events ?? this.events,
    pieces: pieces ?? this.pieces,
    style: style ?? this.style,
    art: art ?? this.art,
    introSeen: introSeen ?? this.introSeen,
    language: language ?? this.language,
  );

  Map<String, dynamic> toJson() => {
    'events': [for (final event in events) event.toJson()],
    'pieces': {
      for (final MapEntry(key: day, value: pieces) in pieces.entries)
        day: [for (final piece in pieces) piece.toJson()],
    },
    'style': style.toJson(),
    'art': [for (final item in art) item.toJson()],
    'introSeen': introSeen,
    'language': language?.code,
  };
}
