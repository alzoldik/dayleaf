import 'dart:math';

import 'package:flutter/painting.dart';

import 'package:dayleaf/features/leaf/art/brush.dart';
import 'package:dayleaf/features/leaf/art/photo_pieces.dart';
import 'package:dayleaf/features/leaf/art/washi.dart';
import 'package:dayleaf/features/leaf/art/writing.dart';
import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/planner/logic/sample_weather.dart';
import 'package:dayleaf/looks/look_kit.dart';
import 'package:dayleaf/looks/looks.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/date_words.dart';
import 'package:dayleaf/shared/language.dart';

/// Every page is drawn at this size, then scaled.
const leafSize = Size(340, 316);
const _radius = 11.0;

extension LeafKit on LeafStyle {
  LookKit get kit => look.kit;

  /// What the page is printed on.
  LeafSheet get sheet => kit.sheet(color);
}

/// How much of a page is worth drawing at the size it is shown.
enum LeafDetail { full, thumb }

void paintLeaf(
  Canvas canvas,
  DateTime day,
  LeafStyle style,
  List<LeafPiece> pieces, {
  LeafDetail detail = LeafDetail.full,
}) {
  canvas
    ..save()
    ..clipPath(leafOutline);
  style.kit.paintPaper(
    canvas,
    style.color,
    style.paper,
    small: detail == LeafDetail.thumb,
  );
  for (final part in [
    LeafPart.art,
    ...LeafPart.values.where((part) => part != LeafPart.art),
  ]) {
    if (!style[part].visible) continue;
    if (detail == LeafDetail.thumb &&
        part != LeafPart.art &&
        part != LeafPart.number) {
      continue;
    }
    _paintPart(canvas, part, style, day);
  }
  for (final piece in pieces) {
    paintPiece(canvas, piece, on: style.sheet.paper);
  }
  canvas.restore();
}

/// A page whose upper edge came off a row of holes.
final Path leafOutline = () {
  final path = Path()..moveTo(0, 2);
  const holes = 34;
  final step = leafSize.width / holes;
  for (var i = 0; i < holes; i++) {
    path
      ..lineTo(step * (i + .3), 0)
      ..lineTo(step * (i + .5), 2.6)
      ..lineTo(step * (i + .7), 0);
  }
  return path
    ..lineTo(leafSize.width, 2)
    ..lineTo(leafSize.width, leafSize.height - _radius)
    ..arcToPoint(
      Offset(leafSize.width - _radius, leafSize.height),
      radius: const Radius.circular(_radius),
    )
    ..lineTo(_radius, leafSize.height)
    ..arcToPoint(
      Offset(0, leafSize.height - _radius),
      radius: const Radius.circular(_radius),
    )
    ..close();
}();

void _paintPart(Canvas canvas, LeafPart part, LeafStyle leaf, DateTime day) {
  final LeafStyle(:language, :sheet, :kit) = leaf;
  final PartStyle(:center, :variant) = leaf[part];
  final at = center + kit.fitOf(part, language).shift;
  final ink = kit.inkOf(day, sheet) ?? sheet.ink;
  final soft = sheet.ink.withValues(alpha: kit.smallPrint);
  canvas
    ..save()
    ..translate(at.dx, at.dy);
  switch (part) {
    case LeafPart.art:
      final home = defaultParts[LeafPart.art]!.center;
      canvas.translate(-home.dx, -home.dy);
      kit.paintDayArt(canvas, day, sheet, language);
    case LeafPart.weather:
      final weather = sampleWeather(day);
      // The words stand after the picture, on whichever side that is.
      final way = language.isArabic ? -1.0 : 1.0;
      canvas.translate(-36 * way, 0);
      skyIcon(weather.sky).paint(canvas, 28, kit.iconsOn(sheet));
      var x = 20.0;
      void write(String words, double y, TextStyle look) {
        final text = leafText(words, look, language: language);
        text.paint(canvas, Offset(way > 0 ? x : -x - text.width, y));
        if (y < 0) x += text.width;
      }

      final high = language.digits('${weather.high}°');
      write(high, -16, _plain(kit, language, 14, sheet.ink, 750));
      final low = language.digits(' / ${weather.low}°');
      write(low, -16, _plain(kit, language, 14, soft, 500));
      x = 20;
      write(sampleCity(language), 2, _plain(kit, language, 9.5, soft, 500));
    case LeafPart.sunrise || LeafPart.sunset:
      final weather = sampleWeather(day);
      final rising = part == LeafPart.sunrise;
      canvas.translate(0, -7);
      (rising ? CuteIcon.sunrise : CuteIcon.sunset).paint(
        canvas,
        27,
        kit.iconsOn(sheet),
      );
      final time = leafText(
        language.clock(rising ? weather.sunrise : weather.sunset),
        _plain(kit, language, 9.5, soft, 600),
        language: language,
      );
      time.paint(canvas, Offset(-time.width / 2, 10));
    case _:
      final text = _partText(kit, part, variant, day, ink, language);
      text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
  }
  canvas.restore();
}

CuteIcon skyIcon(Sky sky) => switch (sky) {
  Sky.sun => CuteIcon.sun,
  Sky.partly => CuteIcon.partly,
  Sky.cloud => CuteIcon.cloud,
  Sky.rain => CuteIcon.rain,
};

/// The room a part takes, for picking it up.
Rect partBounds(LeafPart part, LeafStyle leaf, DateTime day) {
  final style = leaf[part];
  final size = switch (part) {
    LeafPart.art => const Size(300, 190),
    LeafPart.weather => const Size(100, 40),
    LeafPart.sunrise || LeafPart.sunset => const Size(44, 42),
    _ => _partText(
      leaf.kit,
      part,
      style.variant,
      day,
      const Color(0xFF000000),
      leaf.language,
    ).size,
  };
  return Rect.fromCenter(
    center: style.center + leaf.kit.fitOf(part, leaf.language).shift,
    width: max(size.width, 40),
    height: max(size.height, 32),
  );
}

TextPainter _partText(
  LookKit kit,
  LeafPart part,
  int variant,
  DateTime day,
  Color ink,
  Language language,
) {
  final (words, size) = switch ((part, variant)) {
    (LeafPart.number, _) => (language.digits(day.day), 136.0),
    (LeafPart.weekday, 1) => (language.shortWeekday(day), 27.0),
    (LeafPart.weekday, _) => (language.weekdayName(day), 27.0),
    (LeafPart.month, 1) => (language.shortMonth(day), 18.0),
    (LeafPart.month, 2) => (
      language.digits('${day.month}'.padLeft(2, '0')),
      18.0,
    ),
    (LeafPart.month, _) => (language.monthName(day), 18.0),
    (_, 1) => (language.digits("'${'${day.year}'.substring(2)}"), 18.0),
    _ => (language.digits(day.year), 18.0),
  };
  final isNumber = part == LeafPart.number;
  return leafText(
    words,
    kit.letters.title.style(
      language,
      size * kit.fitOf(part, language).size,
      color: size < 20 ? ink.withValues(alpha: .7) : ink,
      height: .95,
      spacing: isNumber ? -5 : 0,
      italic: !isNumber || variant == 1,
    ),
    language: language,
  );
}

TextStyle _plain(
  LookKit kit,
  Language language,
  double size,
  Color color,
  int weight,
) => kit.letters.plain
    .style(language, size, color: color, height: 1.2, weight: weight)
    .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

/// [lift] is 1 while a piece is held above the page and 0 once it sticks. What
/// is written in a colour that would get lost [on] the paper gets an edge.
void paintPiece(Canvas canvas, LeafPiece piece, {double lift = 0, Color? on}) {
  if (piece is StrokePiece) {
    final points = smooth(piece.points, steps: 4);
    if (edgeOn(on, piece.color) case final edge?) {
      canvas.drawPath(
        ribbon(points, piece.width + 4, 1),
        Paint()..color = edge,
      );
    }
    canvas.drawPath(
      ribbon(points, piece.width, 1),
      Paint()..color = Color(piece.color).withValues(alpha: .86),
    );
    return;
  }
  piece as PlacedPiece;
  final place = piece.place;
  canvas
    ..save()
    ..translate(place.center.dx, place.center.dy)
    ..rotate(place.angle)
    ..scale(place.scale * (1 + lift * .08));
  switch (piece) {
    case StickerPiece():
      paintStickerNamed(canvas, piece.sticker, lift: lift);
    case TapePiece():
      paintTapeNamed(canvas, piece.washi, piece.length, lift: lift);
    case TextPiece():
      paintWriting(canvas, piece, lift: lift, on: on);
  }
  canvas.restore();
}

/// The size of a piece before it is scaled.
Size pieceSize(PlacedPiece piece) => switch (piece) {
  StickerPiece() => stickerSizeOf(piece.sticker),
  TapePiece() => Size(piece.length, tapeHeight),
  TextPiece() => writingSize(piece),
};

/// Whether a touch at [point] is on the piece. Thin pieces get a wider edge.
bool pieceContains(PlacedPiece piece, Offset point) {
  final away = point - piece.place.center;
  final cosine = cos(-piece.place.angle);
  final sine = sin(-piece.place.angle);
  final local = Offset(
    away.dx * cosine - away.dy * sine,
    away.dx * sine + away.dy * cosine,
  );
  final size = pieceSize(piece) * piece.place.scale;
  return local.dx.abs() <= max(size.width / 2, 18) &&
      local.dy.abs() <= max(size.height / 2, 18);
}
