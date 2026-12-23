import 'package:flutter/material.dart';

import 'package:dayleaf/features/photos/data/photo_art.dart';
import 'package:dayleaf/features/photos/data/photo_desk.dart';
import 'package:dayleaf/features/photos/presentation/art_camera.dart';

/// Opens the camera and turns what it sees into a sticker or a tape. Null when
/// the user stops on the way.
Future<PhotoArt?> makeArt(
  BuildContext context,
  PhotoDesk desk,
  PhotoArtKind kind,
) => Navigator.of(context).push(
  MaterialPageRoute<PhotoArt>(
    fullscreenDialog: true,
    builder: (_) => ArtCamera(desk: desk, kind: kind),
  ),
);
