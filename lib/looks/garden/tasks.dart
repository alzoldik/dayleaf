import 'dart:ui';

import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/looks/garden/prints.dart';
import 'package:dayleaf/looks/look_kit.dart';

const _ink = Color(0xFF1D2A24);

TaskColors gardenTask(EventTint tint) => switch (tint) {
  EventTint.leaf => const TaskColors(
    Color(0xFFD5E5CC),
    Color(0xFF41703A),
    _ink,
  ),
  EventTint.sky => const TaskColors(Color(0xFFD0E2EF), Color(0xFF32668F), _ink),
  EventTint.plum => const TaskColors(
    Color(0xFFE1D6EC),
    Color(0xFF6D4E98),
    _ink,
  ),
  EventTint.clay => const TaskColors(
    Color(0xFFF5D6C9),
    Color(0xFFA64526),
    _ink,
  ),
  EventTint.sun => const TaskColors(Color(0xFFF6E6B4), Color(0xFF80600B), _ink),
};

/// A piece of tape: toothed ends, and a print that is quiet behind the words.
void paintTapeTask(
  Canvas canvas,
  Size size,
  EventTint tint, {
  required double done,
  required bool fromRight,
}) {
  final colors = gardenTask(tint);
  const depth = 3.6;
  final teeth = (size.height / 6).round();
  final tooth = size.height / teeth;
  final strip = Path()..moveTo(0, 0);
  strip.lineTo(size.width, 0);
  for (var i = 0; i < teeth; i++) {
    strip
      ..lineTo(size.width - depth, tooth * (i + .5))
      ..lineTo(size.width, tooth * (i + 1));
  }
  strip.lineTo(0, size.height);
  for (var i = teeth; i > 0; i--) {
    strip
      ..lineTo(depth, tooth * (i - .5))
      ..lineTo(0, tooth * (i - 1));
  }
  strip.close();

  final (:path, :pen) = tintPrint(tint, Offset.zero & size, scale: 1.25);
  final fade = 1 - done * .5;
  Color print(double alpha) => colors.ink.withValues(alpha: alpha * fade);
  final (start, end) = fromRight
      ? (Offset(size.width, 0), Offset.zero)
      : (Offset.zero, Offset(size.width, 0));
  canvas
    ..drawPath(
      strip.shift(const Offset(0, 1.6)),
      Paint()
        ..color = const Color(0x2E1D2A24)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8),
    )
    ..save()
    ..clipPath(strip)
    ..drawRect(
      Offset.zero & size,
      Paint()
        ..color = Color.lerp(
          colors.paper,
          const Color(0xFFFBFCF9),
          done * .45,
        )!,
    )
    ..drawPath(
      path,
      printPaint(pen)
        ..shader = Gradient.linear(
          start,
          end,
          [print(.28), print(.1), print(.1), print(.5)],
          const [0, .14, .64, 1],
        ),
    )
    ..drawRect(
      Rect.fromLTWH(0, 0, size.width, 4),
      Paint()..color = const Color(0x3DFFFFFF),
    )
    ..drawRect(
      Rect.fromLTWH(0, size.height - 2.5, size.width, 2.5),
      Paint()..color = const Color(0x0F000000),
    )
    ..restore();
}
