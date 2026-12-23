import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:path_provider/path_provider.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/leaf/art/tint_prints.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/shared/cute_icon.dart';

const _side = 360;
final _files = <EventTint, String>{};

/// The picture next to a notification: the leaf on the tape of the task. Drawn
/// once and kept as a file, because the phone shows it without the app.
Future<String?> reminderPicture(EventTint tint) async {
  if (_files[tint] case final path?) return path;
  final folder = await getApplicationSupportDirectory();
  final file = File('${folder.path}/reminder-${tint.name}-1.png');
  if (!file.existsSync()) {
    final recorder = ui.PictureRecorder();
    paintReminderPicture(Canvas(recorder), _side.toDouble(), tint);
    final picture = recorder.endRecording();
    final image = await picture.toImage(_side, _side);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    picture.dispose();
    image.dispose();
    await folder.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List(), flush: true);
  }
  return _files[tint] = file.path;
}

void paintReminderPicture(Canvas canvas, double side, EventTint tint) {
  final colors = eventColors(tint);
  final all = Offset.zero & Size.square(side);
  final (:path, :pen) = tintPrint(tint, all, scale: side / 90);
  canvas
    ..drawRect(all, Paint()..color = colors.paper)
    ..drawPath(path, printPaint(pen)..color = colors.ink.withValues(alpha: .28))
    ..drawCircle(
      all.center,
      side * .37,
      Paint()..color = const Color(0xFFFCF9F0),
    )
    ..translate(all.center.dx, all.center.dy);
  CuteIcon.leaf.paint(canvas, side * .6);
}
