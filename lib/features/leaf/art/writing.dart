import 'dart:math';

import 'package:flutter/painting.dart';

import 'package:dayleaf/features/leaf/art/washi.dart';
import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

/// How far a sticker is cut away from its letters.
const _cut = 5.0;
const _tapeEnds = 15.0;

/// Paints are compared by identity, so each edge keeps its own. That way text
/// with it is measured once.
final _edges = <(int, double), Paint>{};

Paint _edgePaint(int color, double width) => _edges[(color, width)] ??= Paint()
  ..color = Color(color)
  ..style = PaintingStyle.stroke
  ..strokeWidth = width * 2
  ..strokeJoin = StrokeJoin.round
  ..strokeCap = StrokeCap.round;

/// Words the user wrote on a page stay in the language they were written in.
TextPainter _lettersOf(TextPiece piece, {int? edge, double width = 0}) {
  final language = Language.ofText(piece.text) ?? Language.english;
  final (hand, size, weight) = switch (piece.letters) {
    TextLetters.brush => (Lettering.brush, 32.0, null),
    TextLetters.serif => (Lettering.serif, 34.0, null),
    TextLetters.round => (Lettering.round, 29.0, 900),
    TextLetters.poster => (Lettering.poster, 33.0, null),
    TextLetters.gothic => (Lettering.gothic, 32.0, null),
    TextLetters.heavy => (Lettering.heavy, 31.0, null),
    TextLetters.press => (Lettering.press, 32.0, null),
  };
  final style = hand.style(
    language,
    size,
    // Tall letters would be cut off otherwise.
    height: switch (piece.letters) {
      TextLetters.poster => 1.2,
      TextLetters.gothic || TextLetters.press => 1.15,
      _ => 1,
    },
    color: edge == null ? Color(piece.color) : null,
    italic: piece.letters == TextLetters.serif,
    weight: weight,
  );
  return leafText(
    piece.text,
    edge == null ? style : style.copyWith(foreground: _edgePaint(edge, width)),
    language: language,
  );
}

Size writingSize(TextPiece piece) {
  final text = _lettersOf(piece).size;
  return switch (piece.look) {
    TextLook.plain => text,
    TextLook.outline => Size(
      text.width + piece.edgeWidth * 2,
      text.height + piece.edgeWidth * 2,
    ),
    TextLook.sticker => Size(text.width + _cut * 2, text.height + _cut * 2),
    TextLook.tape => Size(
      text.width + _tapeEnds * 2,
      max(text.height + 8, tapeHeight),
    ),
  };
}

/// A thin edge for a colour that nobody would see on [paper], as a page may have
/// moved to another calendar since. Null when it stands out by itself.
Color? edgeOn(Color? paper, int color) {
  if (paper == null) return null;
  final own = Color(color).computeLuminance();
  final below = paper.computeLuminance();
  final isDark = below < .18;
  final contrast = (max(own, below) + .05) / (min(own, below) + .05);
  if (contrast > (isDark ? 2.2 : 1.3)) return null;
  return isDark ? const Color(0xE6F7F1E3) : const Color(0xD92A2622);
}

/// Draws the words around the middle.
void paintWriting(
  Canvas canvas,
  TextPiece piece, {
  double lift = 0,
  Color? on,
}) {
  final text = _lettersOf(piece);
  final at = Offset(-text.width / 2, -text.height / 2);
  switch (piece.look) {
    case TextLook.plain:
      if (edgeOn(on, piece.color) case final edge?) {
        _lettersOf(piece, edge: edge.toARGB32(), width: 1.7).paint(canvas, at);
      }
    case TextLook.outline:
      _lettersOf(
        piece,
        edge: piece.edge,
        width: piece.edgeWidth,
      ).paint(canvas, at);
    case TextLook.sticker:
      // The shadow is a softer copy, so it needs no blur of its own.
      for (final (color, wider, down) in [
        (0x141D2A24, 2.0, 2.4 + lift * 7),
        (0x241D2A24, .8, 1.6 + lift * 6),
      ]) {
        _lettersOf(
          piece,
          edge: color,
          width: _cut + wider,
        ).paint(canvas, at + Offset(0, down));
      }
      _lettersOf(piece, edge: piece.edge, width: _cut).paint(canvas, at);
    case TextLook.tape:
      final size = writingSize(piece);
      final scale = size.height / tapeHeight;
      canvas
        ..save()
        ..scale(scale);
      paintStrip(canvas, size.width / scale, lift: lift, (from, to) {
        canvas.drawRect(
          Rect.fromLTRB(from, -tapeHeight / 2, to, tapeHeight / 2),
          Paint()..color = Color(piece.edge).withValues(alpha: .94),
        );
        final line = Paint()
          ..color = const Color(0x1AFFFFFF)
          ..strokeWidth = .8;
        for (var x = from; x < to; x += 4) {
          canvas.drawLine(Offset(x, -14), Offset(x, 14), line);
        }
      });
      canvas.restore();
  }
  text.paint(canvas, at);
}
