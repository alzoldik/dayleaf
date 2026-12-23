import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

// Short names for the shapes most drawings are made of. All are around their
// middle.

Path oval(double x, double y, double w, double h) =>
    Path()..addOval(Rect.fromCenter(center: Offset(x, y), width: w, height: h));

Path box(double x, double y, double w, double h, [double radius = 4]) =>
    Path()..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, y), width: w, height: h),
        Radius.circular(radius),
      ),
    );

/// Through points given as x and y in turn.
Path lines(List<double> p, {bool close = false}) => Path()
  ..addPolygon([
    for (var i = 0; i + 1 < p.length; i += 2) Offset(p[i], p[i + 1]),
  ], close);

Path curve(double x1, double y1, double cx, double cy, double x2, double y2) =>
    Path()
      ..moveTo(x1, y1)
      ..quadraticBezierTo(cx, cy, x2, y2);

/// A star with [points] ends.
Path star(int points, double outer, double inner, {double from = -pi / 2}) =>
    Path()..addPolygon([
      for (var i = 0; i < points * 2; i++)
        Offset.fromDirection(from + i * pi / points, i.isEven ? outer : inner),
    ], true);

/// A shape with as many even sides.
Path sided(int sides, double radius, {double from = -pi / 2}) => Path()
  ..addPolygon([
    for (var i = 0; i < sides; i++)
      Offset.fromDirection(from + i * 2 * pi / sides, radius),
  ], true);

Path union(List<Path> paths) =>
    paths.reduce((a, b) => Path.combine(PathOperation.union, a, b));

Path without(Path from, Path hole) =>
    Path.combine(PathOperation.difference, from, hole);

Path within(Path area, Path path) =>
    Path.combine(PathOperation.intersect, area, path);

/// A shape that is made larger, turned and then moved.
Path moved(Path path, Offset to, {double scale = 1, double angle = 0}) {
  final c = cos(angle) * scale, s = sin(angle) * scale;
  return path.transform(_matrix(c, s, -s, c, to.dx, to.dy));
}

/// The shape on the other side of the middle.
Path mirrored(Path path) => path.transform(_mirror);

/// The shape on both sides of the middle.
Path both(Path path) => Path()
  ..addPath(path, Offset.zero)
  ..addPath(mirrored(path), Offset.zero);

final _mirror = _matrix(-1, 0, 0, 1, 0, 0);

Float64List _matrix(
  double a,
  double b,
  double c,
  double d,
  double x,
  double y,
) => Float64List.fromList([a, b, 0, 0, c, d, 0, 0, 0, 0, 1, 0, x, y, 0, 1]);

/// A soft uneven patch.
Path blob(Random random, double radius) {
  final points = [
    for (var i = 0; i < 7; i++)
      Offset.fromDirection(
        i * 2 * pi / 7,
        radius * (.6 + random.nextDouble() * .6),
      ),
  ];
  Offset mid(int i) => (points[i % 7] + points[(i + 1) % 7]) / 2;
  final path = Path()..moveTo(mid(0).dx, mid(0).dy);
  for (var i = 1; i <= 7; i++) {
    final p = points[i % 7], m = mid(i);
    path.quadraticBezierTo(p.dx, p.dy, m.dx, m.dy);
  }
  return path..close();
}

Paint fill(Color color) => Paint()..color = color;

Paint pen(Color color, double width) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;
