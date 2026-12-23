import 'dart:typed_data';
import 'dart:ui' as ui;

/// The user's own pictures, ready to draw. Pages are painted in one go and
/// cannot wait for a file, so all pictures are opened before the first page.
final photoShelf = PhotoShelf();

class PhotoShelf {
  final _images = <String, ui.Image>{};

  ui.Image? operator [](String id) => _images[id];

  void put(String id, ui.Image image) => _images[id] = image;

  /// Leaves out pictures that are gone or cannot be read.
  Future<void> fill(
    Iterable<String> ids,
    Future<Uint8List?> Function(String id) read,
  ) => Future.wait([
    for (final id in ids)
      if (!_images.containsKey(id)) _open(id, read),
  ]);

  Future<void> _open(
    String id,
    Future<Uint8List?> Function(String id) read,
  ) async {
    try {
      final bytes = await read(id);
      if (bytes != null) _images[id] = await decodePhoto(bytes);
    } catch (_) {
      // One broken file must not keep the calendar from opening.
    }
  }
}

Future<ui.Image> decodePhoto(Uint8List bytes) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final frame = await codec.getNextFrame();
  codec.dispose();
  return frame.image;
}
