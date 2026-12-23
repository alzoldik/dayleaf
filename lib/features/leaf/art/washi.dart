import 'dart:ui';

const tapeHeight = 27.0;

/// A paper tape: a colour, and a pattern that repeats along it.
class Washi {
  const Washi(this.name, this.base, this.print);

  /// Pages keep their tapes by it, so it stays the same for ever.
  final String name;
  final Color base;

  /// Draws around the middle, [tapeHeight] tall.
  final void Function(Canvas canvas, double from, double to) print;
}

/// Lays a tape around the middle, with ends torn on a toothed blade.
void paintTape(Canvas canvas, Washi washi, double length, {double lift = 0}) =>
    paintStrip(canvas, length, lift: lift, (from, to) {
      canvas.drawRect(
        Rect.fromLTRB(from, -tapeHeight / 2, to, tapeHeight / 2),
        // Slightly clear, so the page shows through as it does with real tape.
        Paint()..color = washi.base.withValues(alpha: .9),
      );
      washi.print(canvas, from, to);
    });

/// The strip itself: its shadow, toothed ends and light, around any print.
void paintStrip(
  Canvas canvas,
  double length,
  void Function(double from, double to) print, {
  double lift = 0,
}) {
  final from = -length / 2;
  final to = length / 2;
  const top = -tapeHeight / 2;
  const teeth = 6;
  const tooth = tapeHeight / teeth;
  final path = Path()..moveTo(from, top);
  path.lineTo(to, top);
  for (var i = 0; i < teeth; i++) {
    path
      ..lineTo(to - 2.6, top + tooth * (i + .5))
      ..lineTo(to, top + tooth * (i + 1));
  }
  path.lineTo(from, -top);
  for (var i = teeth; i > 0; i--) {
    path
      ..lineTo(from + 2.6, top + tooth * (i - .5))
      ..lineTo(from, top + tooth * (i - 1));
  }
  path.close();

  canvas
    ..drawPath(
      path.shift(Offset(0, 1 + lift * 6)),
      Paint()
        ..color = const Color(0xFF1D2A24).withValues(alpha: .2)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1.2 + lift * 4),
    )
    ..save()
    ..clipPath(path);
  print(from, to);
  canvas
    ..drawRect(
      Rect.fromLTRB(from, top, to, top + 3),
      Paint()..color = const Color(0x2EFFFFFF),
    )
    ..drawRect(
      Rect.fromLTRB(from, -top - 2, to, -top),
      Paint()..color = const Color(0x12000000),
    )
    ..restore();
}
