import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';

/// The corner of a piece that sizes and turns it with one finger.
Offset gripOf(PlacedPiece piece) {
  final size = pieceSize(piece) * piece.place.scale;
  final corner = piece is TapePiece
      ? Offset(size.width / 2, 0)
      : Offset(size.width / 2, size.height / 2);
  return piece.place.center + _turned(corner, piece.place.angle);
}

/// Sizes and turns a piece so that its grip goes to [to].
PlacedPiece pullGrip(PlacedPiece piece, Offset to) {
  final from = gripOf(piece) - piece.place.center;
  final way = to - piece.place.center;
  if (way.distance < 6) return piece;
  return resized(
    piece,
    way.distance / from.distance,
    way.direction - from.direction,
  );
}

/// Tape gets longer instead of larger, and everything stays a usable size.
PlacedPiece resized(PlacedPiece piece, double by, double turn) {
  final place = piece.place;
  final angle = _wrapped(place.angle + turn);
  if (piece is TapePiece) {
    return TapePiece(
      washi: piece.washi,
      length: (piece.length * by).clamp(30.0, 420.0),
      place: Placement(place.center, scale: place.scale, angle: angle),
    );
  }
  return piece.at(
    Placement(
      place.center,
      scale: (place.scale * by).clamp(.4, 3.2),
      angle: angle,
    ),
  );
}

/// Pieces may hang over the edge, but not get lost behind it.
Offset keepOnLeaf(Offset center) => Offset(
  center.dx.clamp(0.0, leafSize.width),
  center.dy.clamp(0.0, leafSize.height),
);

/// Tape from where the finger went down to where it is now.
TapePiece tapeBetween(String washi, Offset from, Offset to) => TapePiece(
  washi: washi,
  length: max((to - from).distance, 12),
  place: Placement((from + to) / 2, angle: _flat((to - from).direction)),
);

/// Whether a stroke passes within reach of a point.
bool strokeTouches(StrokePiece stroke, Offset point) {
  final reach = 9 + stroke.width / 2;
  final points = stroke.points;
  if (points.length == 1) return (points.single - point).distance < reach;
  for (var i = 1; i < points.length; i++) {
    final from = points[i - 1];
    final along = points[i] - from;
    final away = point - from;
    final t = along.distanceSquared == 0
        ? 0.0
        : ((away.dx * along.dx + away.dy * along.dy) / along.distanceSquared)
              .clamp(0.0, 1.0);
    if ((away - along * t).distance < reach) return true;
  }
  return false;
}

Offset _turned(Offset point, double angle) => Offset(
  point.dx * cos(angle) - point.dy * sin(angle),
  point.dx * sin(angle) + point.dy * cos(angle),
);

double _wrapped(double angle) => atan2(sin(angle), cos(angle));

/// The same line, never upside down.
double _flat(double angle) => atan(tan(angle));
