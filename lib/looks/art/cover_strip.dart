import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

/// A strip over the upper edge of a page: its shadow, whatever it is made of,
/// and light from above. Covers are drawn in every frame, so there are few and
/// simple shapes in all of this.
void paintCoverStrip(
  Canvas canvas,
  double width,
  double height,
  void Function(Rect area) paint, {
  double radius = 7,
}) {
  final strip = RRect.fromLTRBAndCorners(
    -3,
    -height,
    width + 3,
    1,
    topLeft: Radius.circular(radius),
    topRight: Radius.circular(radius),
    bottomLeft: const Radius.circular(2),
    bottomRight: const Radius.circular(2),
  );
  canvas
    ..drawRRect(
      strip.shift(const Offset(0, 2.5)),
      Paint()
        ..color = const Color(0x59000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    )
    ..save()
    ..clipRRect(strip);
  paint(strip.outerRect);
  canvas
    ..drawRect(
      Rect.fromLTWH(-3, -height, width + 6, 1.4),
      Paint()..color = const Color(0x40FFFFFF),
    )
    ..drawRect(
      Rect.fromLTWH(-3, -1, width + 6, 2),
      Paint()..color = const Color(0x40000000),
    )
    ..restore();
}

/// Leather with its grain, lighter where it bends at the top.
void paintLeather(Canvas canvas, Rect area, Color light, Color dark) {
  final (:bright, :deep) = _grainOf(area);
  Paint dots(Color color) => Paint()
    ..color = color
    ..strokeWidth = 1.3
    ..strokeCap = StrokeCap.round;
  canvas
    ..drawRect(
      area,
      Paint()
        ..shader = Gradient.linear(area.topCenter, area.bottomCenter, [
          light,
          dark,
        ]),
    )
    ..drawRawPoints(PointMode.points, deep, dots(const Color(0x2E000000)))
    ..drawRawPoints(PointMode.points, bright, dots(const Color(0x17FFFFFF)));
}

/// A row of stitches with the holes they went through.
void paintStitches(Canvas canvas, double width, double y, Color thread) {
  final row = _rowOf(width);
  Paint pen(Color color, double width) => Paint()
    ..color = color
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round;
  canvas
    ..save()
    ..translate(0, y + .9)
    ..drawRawPoints(PointMode.lines, row, pen(const Color(0x73000000), 1.5))
    ..translate(0, -.9)
    ..drawRawPoints(PointMode.lines, row, pen(thread, 1.3))
    ..restore();
}

typedef _Grain = ({Float32List bright, Float32List deep});

// Covers come in very few sizes, and these are the same for all of one size.
final _grains = <Rect, _Grain>{};
final _rows = <double, Float32List>{};

_Grain _grainOf(Rect area) {
  if (_grains.length > 12) _grains.clear();
  return _grains[area] ??= () {
    final random = Random(8);
    final count = (area.width * area.height / 15).round();
    Float32List points() => Float32List.fromList([
      for (var i = 0; i < count; i++) ...[
        area.left + random.nextDouble() * area.width,
        area.top + random.nextDouble() * area.height,
      ],
    ]);
    return (bright: points(), deep: points());
  }();
}

Float32List _rowOf(double width) {
  if (_rows.length > 12) _rows.clear();
  return _rows[width] ??= Float32List.fromList([
    for (var x = 3.0; x < width - 1; x += 7.6) ...[x, 0, x + 4.4, 0],
  ]);
}
