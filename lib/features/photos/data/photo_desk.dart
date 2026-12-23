import 'dart:typed_data';
import 'dart:ui';

enum PhotoFrom { camera, library }

/// Why there is no photo.
enum PhotoTrouble {
  cameraDenied,
  photosDenied,
  cameraClosed,
  cameraNotReady,
  notOpened,
  tooOld,
  cutFailed,
  noCutting,
}

class PhotoProblem implements Exception {
  const PhotoProblem(this.trouble, [this.detail]);

  final PhotoTrouble trouble;

  /// What the phone itself said about it.
  final String? detail;
}

/// This device has no camera inside the app, but it may have one outside it.
class NoLiveCamera implements Exception {}

/// The picture of the camera, live, as a texture.
class LiveView {
  const LiveView(this.texture, this.size);

  final int texture;
  final Size size;
}

class Cutout {
  const Cutout(this.png, this.area);

  /// The subject, cut close around it.
  final Uint8List png;

  /// Where it was, in parts of the photo.
  final Rect area;
}

/// Everything about photos that needs the device.
abstract interface class PhotoDesk {
  /// Null when the user changed their mind. Throws a [PhotoProblem].
  Future<Uint8List?> pick(PhotoFrom from);

  /// Throws a [PhotoProblem], or [NoLiveCamera].
  Future<LiveView> openCamera({bool front = false});

  /// After the screen was turned.
  Future<LiveView> turnCamera();

  /// The photo is what the camera shows right now. Throws a [PhotoProblem].
  Future<Uint8List> takePhoto();

  Future<void> closeCamera();

  /// The subject without its background, or null when nothing stands out.
  /// [near] is where the user aimed, in parts of the photo. Throws a
  /// [PhotoProblem] when the cutting itself does not work.
  Future<Cutout?> cutOut(Uint8List photo, {Rect? near});

  Future<void> save(String id, Uint8List png);

  /// Null when the file is gone.
  Future<Uint8List?> read(String id);

  /// Deletes the pictures that are not in [used].
  Future<void> sweep(Set<String> used);
}
