import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/leaf/art/washi.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/dracula/shapes.dart';

const draculaTapes = [
  velvet,
  cobweb,
  Washi('bats', Color(0xFF6A54A8), _bats),
  Washi('chains', Color(0xFF2B2B38), _chains),
  Washi('drips', Color(0xFFF1E6D2), _drips),
  Washi('bones', Color(0xFF3C5E4C), _bones),
  Washi('moons', Color(0xFF24345E), _moons),
  thorns,
];

const velvet = Washi('velvet', Color(0xFF8E1A2E), _velvet);
const cobweb = Washi('web', Color(0xFF241D34), _web);
const thorns = Washi('thorns', Color(0xFFD9C7A6), _thorns);

void _web(Canvas canvas, double from, double to) {
  final thread = pen(const Color(0xC8F1E6D2), .9);
  final faint = pen(const Color(0x4D8E79C4), .8);
  const red = Color(0xFFE5384F);
  var top = true;
  for (var x = from + 4; x < to + 10; x += 38) {
    canvas
      ..drawPath(
        webShape(
          Offset(x, top ? -14 : 14),
          31,
          top ? .12 : pi + .12,
          pi - .24,
          threads: 8,
        ),
        thread,
      )
      ..drawLine(
        Offset(x + 19, top ? 14 : -14),
        Offset(x + 19, top ? 6 : -6),
        faint,
      );
    top = !top;
  }
  // The one who lives there.
  final legs = Path();
  for (final (y, reach) in [(0.0, -2.6), (2.0, .4), (4.0, 3.4)]) {
    legs.addPath(
      both(curve(2.4, y + 1, 6, y + reach - 1.4, 7.4, y + reach + 2)),
      Offset.zero,
    );
  }
  for (var x = from + 60; x < to; x += 114) {
    canvas
      ..drawLine(Offset(x, -14), Offset(x, 0), thread)
      ..drawPath(oval(x, 3, 6.4, 7.4), fill(red))
      ..drawPath(legs.shift(Offset(x, 0)), pen(red, .9));
  }
}

void _bats(Canvas canvas, double from, double to) {
  final random = Random(9);
  final star = fill(const Color(0xFFFFD37A));
  for (var x = from; x < to; x += 7) {
    canvas.drawCircle(
      Offset(x + random.nextDouble() * 6, random.nextDouble() * 24 - 12),
      .5 + random.nextDouble() * .5,
      star,
    );
  }
  final bat = fill(const Color(0xFF1C1629));
  var up = true;
  for (var x = from + 12; x < to + 10; x += 23) {
    canvas.drawPath(
      moved(
        batShape,
        Offset(x, up ? -4.6 : 5.4),
        scale: .62,
        angle: up ? -.18 : .2,
      ),
      bat,
    );
    up = !up;
  }
}

void _velvet(Canvas canvas, double from, double to) {
  const line = Color(0xFFDDA63F);
  final dark = fill(const Color(0xFF6B1021)), thread = pen(line, .9);
  for (var x = from; x < to + 14; x += 14) {
    canvas.drawPath(
      lines([x, -9, x + 7, 0, x, 9, x - 7, 0], close: true),
      dark,
    );
  }
  for (var x = from - 7; x < to + 14; x += 14) {
    canvas
      ..drawPath(lines([x, -9, x + 14, 9]), thread)
      ..drawPath(lines([x, 9, x + 14, -9]), thread)
      ..drawCircle(Offset(x + 7, 0), 1.3, fill(const Color(0xFFF2CC7B)));
  }
  canvas
    ..drawLine(Offset(from, -10.4), Offset(to, -10.4), pen(line, 1.3))
    ..drawLine(Offset(from, 10.4), Offset(to, 10.4), pen(line, 1.3));
}

/// Links that lie flat and links on edge, in turn.
void _chains(Canvas canvas, double from, double to) {
  for (final (y, shift) in [(-6.6, 0.0), (6.6, 9.0)]) {
    for (var x = from - shift; x < to + 18; x += 18) {
      final edge = lines([x + 6.6, y, x + 11.4, y]);
      final flat = box(x, y, 13, 8, 4);
      canvas
        ..drawPath(flat, pen(const Color(0xFF12121B), 4))
        ..drawPath(flat, pen(const Color(0xFF9B9CB4), 2.4))
        ..drawPath(
          flat.shift(const Offset(-.3, -.6)),
          pen(const Color(0x8CF2F2FA), .8),
        )
        ..drawPath(edge, pen(const Color(0xFF12121B), 4.4))
        ..drawPath(edge, pen(const Color(0xFFC9CADB), 2.6));
    }
  }
}

/// Blood that runs down from the upper edge.
void _drips(Canvas canvas, double from, double to) {
  const deep = [6.0, 13.0, 4.0, 18.0, 8.0, 3.0, 15.0, 6.0, 20.0, 5.0, 10.0];
  final run = Path()..moveTo(from, -15);
  var x = from, i = 0;
  while (x < to) {
    final low = -9 + deep[i++ % deep.length];
    run
      ..lineTo(x, -8)
      ..cubicTo(x + 1.6, -8, x + 1.4, low - 3, x + 1.4, low - 2)
      ..arcToPoint(
        Offset(x + 6.6, low - 2),
        radius: const Radius.circular(2.6),
        clockwise: false,
      )
      ..cubicTo(x + 6.6, low - 3, x + 6.4, -8, x + 8, -8);
    x += 10.6;
  }
  run
    ..lineTo(to, -8)
    ..lineTo(to, -15)
    ..close();
  canvas.drawPath(run, fill(blood));
  x = from;
  i = 0;
  while (x < to) {
    final low = -9 + deep[i++ % deep.length];
    if (low > 1) {
      canvas
        ..drawLine(
          Offset(x + 2.9, -6),
          Offset(x + 2.9, low - 3),
          pen(const Color(0x8CFF9AA8), 1),
        )
        ..drawPath(oval(x + 4, low + 6, 2.6, 3.4), fill(blood));
    }
    x += 10.6;
  }
}

void _bones(Canvas canvas, double from, double to) {
  final one = union([
    box(0, 0, 13, 3.6, 1.6),
    for (final side in [-1.0, 1.0])
      for (final up in [-1.0, 1.0]) oval(side * 6.6, up * 1.9, 4.6, 4.4),
  ]);
  final head = without(
    union([oval(0, -1, 10.4, 9.4), box(0, 4, 6, 4.6, 1.4)]),
    both(oval(-2.2, -.6, 2.8, 3)),
  );
  var i = 0;
  for (var x = from + 10; x < to + 10; x += 17) {
    final isHead = i % 3 == 1;
    final at = Offset(x, i.isEven ? -4.6 : 5);
    final shape = isHead
        ? moved(head, at, angle: i.isEven ? .2 : -.2)
        : moved(one, at, angle: const [.5, 0.0, -.6, .9][i % 4]);
    canvas
      ..drawPath(
        shape.shift(const Offset(.6, 1)),
        fill(const Color(0x66172A20)),
      )
      ..drawPath(shape, fill(bone));
    i++;
  }
}

/// The moon as it changes, with stars between.
void _moons(Canvas canvas, double from, double to) {
  const radius = 6.6;
  final disc = oval(0, 0, radius * 2, radius * 2);
  final star4 = star(4, 3.6, 1.1);
  var phase = 0;
  for (var x = from + 9; x < to + 9; x += 21) {
    final at = Offset(x, 0);
    canvas.drawPath(disc.shift(at), fill(const Color(0xFF16203E)));
    final cut = const [4.2, 9.4, 14.0, -9.4, -4.2][phase++ % 5];
    canvas
      ..drawPath(
        (cut == 14.0
                ? disc
                : without(disc, disc.shift(Offset(cut > 0 ? -cut : -cut, 0))))
            .shift(at),
        fill(moonlight),
      )
      ..drawPath(
        star4.shift(at + Offset(10.5, phase.isEven ? -6.4 : 6.4)),
        fill(const Color(0xFFB9C6F0)),
      )
      ..drawCircle(
        at + Offset(10.5, phase.isEven ? 5 : -5),
        .9,
        fill(const Color(0xFFB9C6F0)),
      );
  }
}

void _thorns(Canvas canvas, double from, double to) {
  const stem = Color(0xFF3B5A3A);
  for (final (y, shift) in [(-5.0, 0.0), (5.4, 26.0)]) {
    final branch = vine(from - shift, to + 6, y, 3);
    canvas
      ..drawPath(branch.thorns, fill(stem))
      ..drawPath(branch.stem, pen(stem, 2));
  }
  final petals = oval(0, 0, 8.4, 8);
  for (var x = from + 13; x < to + 8; x += 52) {
    for (final at in [Offset(x, -4), Offset(x + 26, 5)]) {
      canvas
        ..drawPath(petals.shift(at), fill(blood))
        ..drawPath(
          curve(-2.4, .4, 0, -4, 2.4, .2).shift(at),
          pen(const Color(0xFFEE7A88), 1.2),
        )
        ..drawPath(
          curve(-1, 1.6, .6, -.6, 1.4, 1.8).shift(at),
          pen(const Color(0xFF7E1024), 1),
        );
    }
  }
}
