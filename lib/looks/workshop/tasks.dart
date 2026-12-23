import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/art/task_strip.dart';
import 'package:dayleaf/looks/look_kit.dart';
import 'package:dayleaf/looks/workshop/shapes.dart';

const _light = Color(0xFFF6F3E9);

TaskColors workshopTask(EventTint tint) => switch (tint) {
  EventTint.leaf => const TaskColors(
    Color(0xFF565F45),
    Color(0xFFE4E6CC),
    _light,
  ),
  EventTint.sky => const TaskColors(denim, Color(0xFFD3E5F3), _light),
  EventTint.plum => const TaskColors(
    Color(0xFF545B62),
    Color(0xFFE6EAEC),
    _light,
  ),
  EventTint.clay => const TaskColors(
    Color(0xFFA9420F),
    Color(0xFFFFE6D6),
    Color(0xFFFFF6EE),
  ),
  EventTint.sun => const TaskColors(
    Color(0xFFF2B21B),
    Color(0xFF231D0F),
    Color(0xFF1B170E),
  ),
};

/// A plate with cut corners.
void paintPlateTask(
  Canvas canvas,
  Size size,
  EventTint tint, {
  required double done,
  required bool fromRight,
}) {
  const cut = 7.0;
  final Size(:width, :height) = size;
  final outline = lines([
    cut, 0, width - cut, 0, width, cut, width, height - cut, //
    width - cut, height, cut, height, 0, height - cut, 0, cut,
  ], close: true);
  final colors = workshopTask(tint);
  paintTaskStrip(
    canvas,
    size,
    outline,
    paper: Color.lerp(colors.paper, const Color(0xFF343A40), done * .3)!,
    print: () {
      canvas.save();
      if (fromRight) {
        canvas
          ..translate(width, 0)
          ..scale(-1, 1);
      }
      _print(
        canvas,
        Offset.zero & size,
        tint,
        fade: 1 - .45 * done,
        isStrip: true,
      );
      canvas.restore();
    },
  );
}

void paintWorkshopPrint(
  Canvas canvas,
  Rect area,
  EventTint tint, {
  required double scale,
  required bool quiet,
}) {
  canvas
    ..drawRect(area, fill(workshopTask(tint).paper))
    ..save()
    ..clipRect(area);
  _print(canvas, area, tint, scale: scale, fade: quiet ? .5 : 1);
  canvas.restore();
}

/// On a strip the middle is kept free for the words.
void _print(
  Canvas canvas,
  Rect area,
  EventTint tint, {
  double scale = 1,
  required double fade,
  bool isStrip = false,
}) {
  final Rect(:left, :top, :right, :bottom, :width, :height) = area;
  final ink = workshopTask(tint).ink;
  Color faint(double alpha) => ink.withValues(alpha: alpha * fade);
  switch (tint) {
    case EventTint.sun:
      final bars = Path();
      final deep = isStrip ? 5.4 : height;
      final slope = deep * .8, gap = 15 * scale;
      for (final from in [top, if (isStrip) bottom - deep]) {
        for (var x = left - slope - gap; x < right; x += gap) {
          bars.addPath(
            lines([
              x, from + deep, x + gap / 2, from + deep, //
              x + gap / 2 + slope, from, x + slope, from,
            ], close: true),
            Offset.zero,
          );
        }
      }
      canvas.drawPath(
        bars,
        fill(const Color(0xFF1E2327).withValues(alpha: fade)),
      );
    case EventTint.leaf:
      for (final (path, color) in _camouflage(area, scale)) {
        canvas.drawPath(path, fill(color.withValues(alpha: .62 * fade)));
      }
    case EventTint.sky:
      final weave = Path(), thread = Path();
      for (var x = left - height; x < right; x += 3.4 * scale) {
        weave
          ..moveTo(x, bottom)
          ..lineTo(x + height, top);
      }
      final seams = isStrip
          ? [top + 5, top + 8.4, bottom - 8.4, bottom - 5]
          : [
              for (var y = top + 5 * scale; y < bottom; y += 26 * scale) ...[
                y,
                y + 3.4 * scale,
              ],
            ];
      for (final y in seams) {
        for (var x = left + 9; x < right - 4; x += 7 * scale) {
          thread
            ..moveTo(x, y)
            ..lineTo(x + 4 * scale, y);
        }
      }
      canvas
        ..drawPath(weave, pen(faint(.1), 1))
        ..drawPath(
          thread,
          pen(
            const Color(0xFFE9A24A).withValues(alpha: .95 * fade),
            1.5 * scale,
          ),
        );
    case EventTint.plum:
      final from = isStrip ? left + width * .56 : left;
      final raised = studs(
        Rect.fromLTRB(from, top + 1, right, bottom),
        13 * scale,
        size: .74 * scale,
      );
      canvas
        ..drawPath(
          raised.shift(Offset(.7 * scale, scale)),
          fill(Color.fromRGBO(16, 20, 24, .5 * fade)),
        )
        ..drawPath(raised, fill(faint(isStrip ? .3 : .42)));
      if (!isStrip) return;
      final rivets = Path();
      for (final x in [left + 9.5, right - 9.5]) {
        for (final y in [top + 8.5, bottom - 8.5]) {
          rivets.addOval(Rect.fromCircle(center: Offset(x, y), radius: 2.5));
        }
      }
      canvas
        ..drawPath(
          rivets.shift(const Offset(0, .9)),
          fill(Color.fromRGBO(16, 20, 24, .7 * fade)),
        )
        ..drawPath(rivets, fill(const Color(0xFFD5DBDD)));
    case EventTint.clay:
      // A tyre went over it.
      final tread = Path();
      final step = 11 * scale;
      final from = isStrip ? left + width * .52 : left;
      for (var x = from; x < right + step; x += step) {
        for (final (y, side) in [
          (area.center.dy - 1.4 * scale, -1.0),
          (area.center.dy + 1.4 * scale, 1.0),
        ]) {
          final far = isStrip ? height * .3 : height / 2 + 4;
          tread.addPath(
            lines([
              x, y, x + 5.4 * scale, y, //
              x + 5.4 * scale - 9 * scale, y + side * far,
              x - 9 * scale, y + side * far,
            ], close: true),
            Offset.zero,
          );
          if (!isStrip) continue;
          tread.addRect(
            Rect.fromLTRB(
              x - 9 * scale,
              min(y + side * (far + 3), y + side * height),
              x - 2 * scale,
              max(y + side * (far + 3), y + side * height),
            ),
          );
        }
      }
      canvas.drawPath(
        tread,
        fill(const Color(0xFF3B1204).withValues(alpha: .34 * fade)),
      );
  }
}

typedef _Patches = List<(Path, Color)>;

final _camos = <(Rect, double), _Patches>{};

/// Kept, because all strips of one size have the same.
_Patches _camouflage(Rect area, double scale) {
  if (_camos.length > 24) _camos.clear();
  return _camos[(area, scale)] ??= () {
    final random = Random(4);
    final rows = max(1, (area.height / (44 * scale)).round());
    final columns = max(3, (area.width / (42 * scale)).round());
    return [
      for (final (color, radius) in const [
        (Color(0xFF7D8463), 15.0),
        (Color(0xFF3A4130), 13.0),
        (Color(0xFF23291F), 9.0),
      ])
        (
          () {
            final all = Path();
            for (var i = 0; i < rows * columns; i++) {
              final at = Offset(
                area.left +
                    area.width * (i % columns + random.nextDouble()) / columns,
                area.top +
                    area.height * (i ~/ columns + random.nextDouble()) / rows,
              );
              all.addPath(
                moved(
                  blob(random, radius * scale),
                  at,
                  angle: random.nextDouble() * 3,
                ),
                Offset.zero,
              );
            }
            return all;
          }(),
          color,
        ),
    ];
  }();
}
