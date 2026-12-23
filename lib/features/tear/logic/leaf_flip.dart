import 'dart:math';
import 'dart:ui';

/// A page on its way up and over the cloth, carried by the wind. [t] goes from
/// 0, flat on the pad, to 1, gone.
class LeafFlip {
  LeafFlip(this.t, {this.lean = 0});

  static const across = 8;
  static const down = 14;

  final double t;

  /// Which lower corner comes up first: below 0 the left, above 0 the right.
  final double lean;

  static const _turned = 2.75;
  static const _eye = 1500.0;

  double get opacity => 1 - pow(_fly, 5).toDouble();

  /// 0 while the page is still held, then up to 1 as it blows away.
  double get _fly => ((t - .5) / .5).clamp(0.0, 1.0);

  /// Where the corners of the grid are, row by row, with how far each part has
  /// turned: past a quarter turn its back shows.
  ({List<Offset> points, List<double> turns}) place(Size size) {
    final points = List.filled((across + 1) * (down + 1), Offset.zero);
    final turns = List.filled(points.length, 0.0);
    final step = size.height / down;
    for (var x = 0; x <= across; x++) {
      final u = x / across;
      var y = 0.0;
      var z = 0.0;
      for (var row = 0; row <= down; row++) {
        final v = row / down;
        // The lower edge comes up first and the bend runs towards the cloth.
        final late = (1 - v) * .5 + (.5 - (u - .5) * lean) * .18;
        final raised = ((t * 1.9 - late) / 1.2).clamp(0.0, 1.0);
        final turn = _turned * raised * raised * (3 - 2 * raised);
        if (row > 0) {
          y += cos(turn) * step;
          z += sin(turn) * step;
        }
        final near = _eye / (_eye - z);
        final at = y * row / row.clamp(1, down);
        points[row * (across + 1) + x] = Offset(
          size.width / 2 + (u - .5) * size.width * near,
          size.height * .3 + (at - size.height * .3) * near,
        );
        turns[row * (across + 1) + x] = turn;
      }
    }
    if (_fly > 0) _blowAway(points, size);
    return (points: points, turns: turns);
  }

  /// Off its holes, the page tumbles up and gets smaller with the distance.
  void _blowAway(List<Offset> points, Size size) {
    final middle = Offset(size.width / 2, -size.height * .42);
    final side = lean < 0 ? -1.0 : 1.0;
    final turn = 1.1 * side * _fly * _fly;
    final scale = 1 - .72 * _fly;
    final away =
        middle + Offset(210 * side * _fly * _fly, -330.0 * pow(_fly, 1.6));
    for (var i = 0; i < points.length; i++) {
      final from = (points[i] - middle) * scale;
      points[i] =
          away +
          Offset(
            from.dx * cos(turn) - from.dy * sin(turn),
            from.dx * sin(turn) + from.dy * cos(turn),
          );
    }
  }
}

/// When each of [count] pages sets off, as parts of the whole. The first ones
/// follow close on each other and the last ones take their time.
({double start, double length}) flipSpan(int index, int count) {
  if (count == 1) return (start: 0, length: 1);
  const length = .44;
  final part = pow(index / (count - 1), 1.45).toDouble();
  return (start: part * (1 - length), length: length);
}
