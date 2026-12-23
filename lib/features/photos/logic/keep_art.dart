import 'dart:typed_data';
import 'dart:ui';

import 'package:dayleaf/features/photos/data/photo_art.dart';
import 'package:dayleaf/features/photos/data/photo_desk.dart';
import 'package:dayleaf/features/photos/logic/photo_shelf.dart';

/// Saves a finished picture and puts it on the shelf.
Future<PhotoArt> keepArt(
  PhotoDesk desk,
  PhotoArtKind kind,
  Image picture,
) async {
  final art = PhotoArt(
    id: '${kind.name}-${DateTime.now().microsecondsSinceEpoch}',
    kind: kind,
  );
  final png = await picture.toByteData(format: ImageByteFormat.png);
  await desk.save(art.id, Uint8List.sublistView(png!));
  photoShelf.put(art.id, picture);
  return art;
}
