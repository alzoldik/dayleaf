import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/leaf/art/brush.dart';
import 'package:dayleaf/features/leaf/art/motifs.dart';
import 'package:dayleaf/shared/dates.dart';

typedef _Touch = ({Offset at, double size, double angle});

/// Arrangements that leave the middle free for the date.
const _arrangements = <List<_Touch>>[
  [
    (at: Offset(66, 118), size: 1.02, angle: -.16),
    (at: Offset(280, 204), size: 1.04, angle: .12),
  ],
  [(at: Offset(282, 172), size: 1.12, angle: .05)],
  [
    (at: Offset(60, 176), size: 1.12, angle: -.08),
    (at: Offset(280, 118), size: .7, angle: .2),
  ],
  [
    (at: Offset(60, 104), size: .72, angle: -.2),
    (at: Offset(284, 122), size: .8, angle: .15),
    (at: Offset(66, 204), size: .82, angle: .1),
    (at: Offset(276, 222), size: .92, angle: -.1),
  ],
];

const _dabs = [0xFF4F86B8, 0xFF5C8A4E, 0xFFE98A2E, 0xFFE07A8B];

/// The drawing printed on a day. Neighbouring days never share one.
void paintDayArt(Canvas canvas, DateTime day, {required Color ink}) {
  final number = daysBetween(DateTime(2000), day);
  final motif = Motif.values[(number * 5) % Motif.values.length];
  final touches = _arrangements[(number + number ~/ 12) % _arrangements.length];
  final random = Random(number);

  for (final touch in touches) {
    canvas
      ..save()
      ..translate(touch.at.dx, touch.at.dy)
      ..rotate(touch.angle)
      ..scale(touch.size)
      ..translate(-50, -50);
    for (final brush in motif.brushes) {
      paintBrush(canvas, brush, ink: ink);
    }
    canvas.restore();
  }

  // Loose touches around the edge, as if the brush was being cleaned.
  final dab = _dabs[random.nextInt(_dabs.length)];
  for (var i = 0; i < 7; i++) {
    final x = random.nextBool()
        ? 18 + random.nextDouble() * 90
        : 232 + random.nextDouble() * 86;
    final y = 72 + random.nextDouble() * 180;
    final near = touches.any(
      (touch) => (touch.at - Offset(x, y)).distance < 56 * touch.size,
    );
    if (near) continue;
    final bend = random.nextDouble() * 10 - 5;
    paintBrush(
      canvas,
      Brush(dab, 3.6, [x - 11, y + bend, x, y - bend / 2, x + 11, y + bend]),
      ink: ink,
    );
  }
}
