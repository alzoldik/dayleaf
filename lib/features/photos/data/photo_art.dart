enum PhotoArtKind { sticker, washi }

/// A sticker or a tape the user made from a photo. The picture is a file.
class PhotoArt {
  const PhotoArt({required this.id, required this.kind});

  factory PhotoArt.fromJson(Map<String, dynamic> json) => PhotoArt(
    id: json['id'] as String,
    kind: PhotoArtKind.values.byName(json['kind'] as String),
  );

  final String id;
  final PhotoArtKind kind;

  /// What a piece on a page keeps, next to the names of the drawn ones.
  String get name => '$_prefix$id';

  Map<String, dynamic> toJson() => {'id': id, 'kind': kind.name};

  static const _prefix = 'photo:';

  static String? idIn(String name) =>
      name.startsWith(_prefix) ? name.substring(_prefix.length) : null;
}
