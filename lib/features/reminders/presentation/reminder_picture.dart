import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:path_provider/path_provider.dart';

import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/looks/looks.dart';

const _side = 360;
final _files = <(Look, EventTint), String>{};

/// The picture next to a notification: who shows the calendar around, on the
/// strip of the task. Drawn once and kept as a file, because the phone shows it
/// without the app.
Future<String?> reminderPicture(Look look, EventTint tint) async {
  if (_files[(look, tint)] case final path?) return path;
  final folder = await getApplicationSupportDirectory();
  final file = File('${folder.path}/reminder-${look.name}-${tint.name}-1.png');
  if (!file.existsSync()) {
    final recorder = ui.PictureRecorder();
    paintReminderPicture(Canvas(recorder), _side.toDouble(), look, tint);
    final picture = recorder.endRecording();
    final image = await picture.toImage(_side, _side);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    picture.dispose();
    image.dispose();
    await folder.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List(), flush: true);
  }
  return _files[(look, tint)] = file.path;
}

void paintReminderPicture(
  Canvas canvas,
  double side,
  Look look,
  EventTint tint,
) {
  final kit = look.kit;
  final all = Offset.zero & Size.square(side);
  kit.paintTint(canvas, all, tint, scale: side / 90, quiet: true);
  canvas
    ..drawCircle(all.center, side * .37, Paint()..color = kit.note.paper)
    ..translate(all.center.dx, all.center.dy);
  kit.paintGuide(canvas, side * .6);
}
