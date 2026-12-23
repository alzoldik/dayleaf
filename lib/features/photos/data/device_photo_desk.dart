import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'package:dayleaf/features/photos/data/photo_desk.dart';

/// Photos stay on this device. The camera and the cutting are in
/// ios/Runner/LiveCamera.swift and ios/Runner/SubjectCutter.swift.
class DevicePhotoDesk implements PhotoDesk {
  static const _cutter = MethodChannel('dayleaf/subject_cutter');
  static const _camera = MethodChannel('dayleaf/camera');

  final _picker = ImagePicker();

  @override
  Future<Uint8List?> pick(PhotoFrom from) async {
    try {
      final photo = await _picker.pickImage(
        source: switch (from) {
          PhotoFrom.camera => ImageSource.camera,
          PhotoFrom.library => ImageSource.gallery,
        },
        maxWidth: 1600,
        maxHeight: 1600,
        requestFullMetadata: false,
      );
      return await photo?.readAsBytes();
    } on PlatformException catch (error) {
      throw PhotoProblem(switch (error.code) {
        'camera_access_denied' ||
        'camera_access_restricted' => PhotoTrouble.cameraDenied,
        'photo_access_denied' => PhotoTrouble.photosDenied,
        _ when from == PhotoFrom.camera => PhotoTrouble.cameraClosed,
        _ => PhotoTrouble.notOpened,
      });
    }
  }

  @override
  Future<LiveView> openCamera({bool front = false}) => _live('open', front);

  @override
  Future<LiveView> turnCamera() => _live('turn');

  Future<LiveView> _live(String method, [Object? arguments]) async {
    try {
      final view = await _camera.invokeMapMethod<String, Object?>(
        method,
        arguments,
      );
      return LiveView(
        view!['texture']! as int,
        Size(view['width']! as double, view['height']! as double),
      );
    } on MissingPluginException {
      // Android has no camera inside the app yet.
      throw NoLiveCamera();
    } on PlatformException catch (error) {
      throw PhotoProblem(
        error.code == 'denied'
            ? PhotoTrouble.cameraDenied
            : PhotoTrouble.cameraClosed,
      );
    }
  }

  @override
  Future<Uint8List> takePhoto() async {
    try {
      return (await _camera.invokeMethod<Uint8List>('take'))!;
    } on PlatformException {
      throw const PhotoProblem(PhotoTrouble.cameraNotReady);
    }
  }

  @override
  Future<void> closeCamera() async {
    try {
      await _camera.invokeMethod<void>('close');
    } on MissingPluginException {
      // Nothing was open.
    }
  }

  @override
  Future<Cutout?> cutOut(Uint8List photo, {Rect? near}) async {
    try {
      final found = await _cutter.invokeMapMethod<String, Object?>('cutOut', {
        'photo': photo,
        if (near != null)
          'near': [near.left, near.top, near.width, near.height],
      });
      if (found == null) return null;
      final [left, top, width, height] = (found['area']! as List)
          .cast<double>();
      return Cutout(
        found['png']! as Uint8List,
        Rect.fromLTWH(left, top, width, height),
      );
    } on PlatformException catch (error) {
      throw switch (error.code) {
        'too_old' => const PhotoProblem(PhotoTrouble.tooOld),
        'bad_photo' => const PhotoProblem(PhotoTrouble.notOpened),
        _ => PhotoProblem(PhotoTrouble.cutFailed, error.message ?? error.code),
      };
    } on MissingPluginException {
      throw const PhotoProblem(PhotoTrouble.noCutting);
    }
  }

  @override
  Future<void> save(String id, Uint8List png) async {
    final folder = await _folder();
    // Written next to it first, so a half-written picture never gets its name.
    final draft = File('${folder.path}/$id.tmp');
    await draft.writeAsBytes(png, flush: true);
    await draft.rename('${folder.path}/$id.png');
  }

  @override
  Future<Uint8List?> read(String id) async {
    final file = File('${(await _folder()).path}/$id.png');
    return await file.exists() ? file.readAsBytes() : null;
  }

  @override
  Future<void> sweep(Set<String> used) async {
    await for (final file in (await _folder()).list()) {
      final name = file.uri.pathSegments.last;
      final id = name.substring(0, name.lastIndexOf('.').clamp(0, name.length));
      if (!used.contains(id)) await file.delete();
    }
  }

  Future<Directory> _folder() async {
    final documents = await getApplicationDocumentsDirectory();
    return Directory('${documents.path}/art').create(recursive: true);
  }
}
