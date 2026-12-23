import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/art/task_strip.dart';
import 'package:dayleaf/looks/look_kit.dart';
import 'package:dayleaf/looks/oldtime/shapes.dart';

const _words = Color(0xFF2A2018);

TaskColors oldtimeTask(EventTint tint) => switch (tint) {
  EventTint.leaf => const TaskColors(
    Color(0xFFCDD2A2),
    Color(0xFF4A5520),
    _words,
  ),
  EventTint.sky => const TaskColors(
    Color(0xFFBFD8D2),
    Color(0xFF1D5C62),
    _words,
  ),
  EventTint.plum => const TaskColors(
    Color(0xFFE2C6CD),
    Color(0xFF7A2F4C),
    _words,
  ),
  EventTint.clay => const TaskColors(
    Color(0xFFF7EBCB),
    Color(0xFFA8261D),
    _words,
  ),
  EventTint.sun => const TaskColors(
    Color(0xFFF0CF7A),
    Color(0xFF6B4508),
    _words,
  ),
};

/// A ticket from a roll, with half a hole where the next one was.
void paintTicketTask(
  Canvas canvas,
  Size size,
  EventTint tint, {
  required double done,
  required bool fromRight,
}) {
  final Size(:width, :height) = size;
  final colors = oldtimeTask(tint);
  paintTaskStrip(
    canvas,
    size,
    _ticket(size),
    paper: Color.lerp(colors.paper, const Color(0xFFE6DAB8), done * .5)!,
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
        fade: 1 - .5 * done,
        isStrip: true,
      );
      canvas.restore();
    },
  );
}

void paintOldtimePrint(
  Canvas canvas,
  Rect area,
  EventTint tint, {
  required double scale,
  required bool quiet,
}) {
  canvas
    ..drawRect(area, fill(oldtimeTask(tint).paper))
    ..save()
    ..clipRect(area);
  _print(canvas, area, tint, scale: scale, fade: quiet ? .5 : 1);
  canvas.restore();
}

Path _ticket(Size size) {
  final Size(:width, :height) = size;
  const hole = 2.7;
  final count = (height / 9).floor();
  final gap = height / count;
  final path = Path()
    ..moveTo(0, 0)
    ..lineTo(width, 0);
  for (var i = 0; i < count; i++) {
    final y = gap * (i + .5);
    path
      ..lineTo(width, y - hole)
      ..arcToPoint(
        Offset(width, y + hole),
        radius: const Radius.circular(hole),
        clockwise: false,
      );
  }
  path
    ..lineTo(width, height)
    ..lineTo(0, height);
  for (var i = count - 1; i >= 0; i--) {
    final y = gap * (i + .5);
    path
      ..lineTo(0, y + hole)
      ..arcToPoint(
        Offset(0, y - hole),
        radius: const Radius.circular(hole),
        clockwise: false,
      );
  }
  return path..close();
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
  final ink = oldtimeTask(tint).ink;
  Color faint(double alpha) => ink.withValues(alpha: alpha * fade);
  final far = isStrip ? left + width * .54 : left;
  switch (tint) {
    case EventTint.clay:
      // The border of a tent.
      final red = Path(), blue = Path();
      final unit = isStrip ? .72 : scale;
      final rows = isStrip
          ? [(top, 1.0), (bottom, -1.0)]
          : [for (var y = top; y < bottom; y += 21 * scale) (y, 1.0)];
      for (final (y, way) in rows) {
        blue.addRect(
          Rect.fromPoints(Offset(left, y), Offset(right, y + 3 * way * unit)),
        );
        for (var x = left + 2; x < right; x += 11 * unit) {
          red.addPath(
            lines([
              x, y + 4.4 * way * unit, //
              x + 9 * unit, y + 4.4 * way * unit,
              x + 4.5 * unit, y + 9.4 * way * unit,
            ], close: true),
            Offset.zero,
          );
        }
      }
      canvas
        ..drawPath(blue, fill(indigo.withValues(alpha: fade)))
        ..drawPath(red, fill(const Color(0xFFC02F22).withValues(alpha: fade)));
    case EventTint.sky:
      // Waves inside of a double frame, as on a share of a canal.
      final waves = Path();
      for (var y = top + 6 * scale; y < bottom + 6; y += 6.4 * scale) {
        waves.moveTo(far, y);
        for (var x = far; x < right; x += 14 * scale) {
          waves
            ..relativeQuadraticBezierTo(3.5 * scale, -4 * scale, 7 * scale, 0)
            ..relativeQuadraticBezierTo(3.5 * scale, 4 * scale, 7 * scale, 0);
        }
      }
      canvas.drawPath(waves, pen(faint(isStrip ? .24 : .34), 1.1 * scale));
      if (!isStrip) return;
      final frame = Rect.fromLTRB(left + 7, top + 4.4, right - 7, bottom - 4.4);
      canvas
        ..drawRect(frame, pen(faint(.75), 1.3))
        ..drawRect(frame.deflate(2.6), pen(faint(.45), .7));
    case EventTint.sun:
      // Columns of a newspaper.
      final random = Random(5);
      final text = Path(), rules = Path();
      for (var x = far + 4; x < right - 4; x += 46 * scale) {
        for (var y = top + 7; y < bottom - 4; y += 4.6 * scale) {
          text
            ..moveTo(x + random.nextDouble() * 9 * scale, y)
            ..lineTo(x + 37 * scale, y);
        }
        rules
          ..moveTo(x + 41.5 * scale, top + 6)
          ..lineTo(x + 41.5 * scale, bottom - 6);
      }
      canvas
        ..drawPath(text, pen(faint(.24), 1.4 * scale))
        ..drawPath(rules, pen(faint(.34), .8 * scale));
    case EventTint.leaf:
      // Somebody at the post office was in a hurry.
      void mark(Offset at, double size) {
        final waves = Path();
        for (var i = -2; i <= 2; i++) {
          waves.moveTo(at.dx - 18 * size, at.dy + i * 5.4 * size);
          for (var k = 0; k < 3; k++) {
            waves
              ..relativeQuadraticBezierTo(-5 * size, -4 * size, -10 * size, 0)
              ..relativeQuadraticBezierTo(-5 * size, 4 * size, -10 * size, 0);
          }
        }
        canvas
          ..drawPath(waves, pen(faint(.3), 1.3 * size))
          ..drawCircle(at, 17 * size, pen(faint(.42), 1.5 * size))
          ..drawCircle(at, 11.4 * size, pen(faint(.34), .9 * size))
          ..drawPath(tentStar(5.6 * size).shift(at), fill(faint(.34)));
        for (var i = 0; i < 12; i++) {
          final way = Offset.fromDirection(i * pi / 6, 14.2 * size);
          canvas.drawCircle(at + way, 1.1 * size, fill(faint(.4)));
        }
      }

      if (isStrip) {
        mark(Offset(right - 74, area.center.dy + 3), min(1, height / 42));
      } else {
        for (var y = top + 6 * scale; y < bottom + 20; y += 44 * scale) {
          for (
            var x = left + ((y - top) ~/ (44 * scale)).isEven.offset * scale;
            x < right + 40;
            x += 86 * scale
          ) {
            mark(Offset(x, y), scale);
          }
        }
      }
    case EventTint.plum:
      final stars = Path(), knots = Path();
      final step = 17 * scale;
      var isOdd = false;
      for (var y = top + 3 * scale; y < bottom + step; y += step * .5) {
        for (
          var x = far + (isOdd ? step / 2 : 0);
          x < right + step;
          x += step
        ) {
          stars.addPath(tentStar(5.4 * scale), Offset(x, y));
          knots.addPath(sided(4, 1.6 * scale), Offset(x + step / 2, y));
        }
        isOdd = !isOdd;
      }
      canvas
        ..drawPath(stars, pen(faint(isStrip ? .3 : .42), 1 * scale))
        ..drawPath(knots, fill(faint(isStrip ? .3 : .42)));
  }
}

extension on bool {
  /// Every second row of marks stands between those of the row above.
  double get offset => this ? 22 : 65;
}
