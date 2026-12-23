import 'dart:ui';

/// What is written on lies on a strip: its shadow, its own colour, a print and
/// some light along the upper edge.
void paintTaskStrip(
  Canvas canvas,
  Size size,
  Path outline, {
  required Color paper,
  required void Function() print,
}) {
  canvas
    ..drawPath(
      outline.shift(const Offset(0, 1.8)),
      Paint()
        ..color = const Color(0x4D000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    )
    ..save()
    ..clipPath(outline)
    ..drawRect(Offset.zero & size, Paint()..color = paper);
  print();
  canvas
    ..drawRect(
      Rect.fromLTWH(0, 0, size.width, 1.6),
      Paint()..color = const Color(0x2EFFFFFF),
    )
    ..drawRect(
      Rect.fromLTWH(0, size.height - 2, size.width, 2),
      Paint()..color = const Color(0x26000000),
    )
    ..restore();
}

/// A print that is quiet behind the words and louder at the ends of a strip.
Shader quietBehindWords(
  Size size,
  Color ink, {
  required bool fromRight,
  double fade = 1,
  double start = .3,
  double middle = .1,
  double end = .5,
}) {
  Color at(double alpha) => ink.withValues(alpha: alpha * fade);
  final (from, to) = fromRight
      ? (Offset(size.width, 0), Offset.zero)
      : (Offset.zero, Offset(size.width, 0));
  return Gradient.linear(
    from,
    to,
    [at(start), at(middle), at(middle), at(end)],
    const [0, .18, .6, 1],
  );
}
