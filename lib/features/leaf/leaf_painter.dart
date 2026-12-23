import 'dart:math';

import 'package:flutter/painting.dart';

import 'package:dayleaf/features/leaf/art/brush.dart';
import 'package:dayleaf/features/leaf/art/day_art.dart';
import 'package:dayleaf/features/leaf/art/photo_pieces.dart';
import 'package:dayleaf/features/leaf/art/washi.dart';
import 'package:dayleaf/features/leaf/art/writing.dart';
import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/planner/logic/sample_weather.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/date_words.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

/// Every page is drawn at this size, then scaled.
const leafSize = Size(340, 316);
const _radius = 11.0;

Color leafInk(LeafColor color) =>
    color.isDark ? const Color(0xFFF1EEDF) : const Color(0xFF1D2A24);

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
  paintPaper(canvas, style.color, style.paper, detail: detail);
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
    paintPart(
      canvas,
      part,
      style[part],
      day,
      leafInk(style.color),
      style.language,
    );
  }
  for (final piece in pieces) {
    paintPiece(canvas, piece);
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

void paintPaper(
  Canvas canvas,
  LeafColor color,
  LeafPaper paper, {
  LeafDetail detail = LeafDetail.full,
}) {
  canvas.drawRect(Offset.zero & leafSize, Paint()..color = Color(color.value));
  if (detail == LeafDetail.thumb) return;

  // Fibres.
  final random = Random(11);
  final light = Paint()..color = const Color(0x1AFFFFFF);
  final dark = Paint()..color = leafInk(color).withValues(alpha: .035);
  for (var i = 0; i < 420; i++) {
    final at = Offset(
      random.nextDouble() * leafSize.width,
      random.nextDouble() * leafSize.height,
    );
    final along = Offset.fromDirection(
      random.nextDouble() * pi,
      1 + random.nextDouble() * 4,
    );
    canvas.drawLine(at, at + along, i.isEven ? light : dark);
  }

  final print = Paint()
    ..color = leafInk(color).withValues(alpha: color.isDark ? .13 : .1)
    ..strokeWidth = .8;
  const gap = 19.0;
  switch (paper) {
    case LeafPaper.plain:
      break;
    case LeafPaper.ruled:
      for (var y = 72.0; y < leafSize.height - 8; y += gap) {
        canvas.drawLine(Offset(12, y), Offset(leafSize.width - 12, y), print);
      }
    case LeafPaper.dotted:
      for (var y = 15.0; y < leafSize.height; y += gap) {
        for (var x = 18.0; x < leafSize.width; x += gap) {
          canvas.drawCircle(Offset(x, y), 1.1, print);
        }
      }
    case LeafPaper.squared:
      for (var y = 15.0; y < leafSize.height; y += gap) {
        canvas.drawLine(Offset(0, y), Offset(leafSize.width, y), print);
      }
      for (var x = 18.0; x < leafSize.width; x += gap) {
        canvas.drawLine(Offset(x, 0), Offset(x, leafSize.height), print);
      }
  }
}

void paintPart(
  Canvas canvas,
  LeafPart part,
  PartStyle style,
  DateTime day,
  Color ink,
  Language language,
) {
  canvas
    ..save()
    ..translate(style.center.dx, style.center.dy);
  final soft = ink.withValues(alpha: .62);
  switch (part) {
    case LeafPart.art:
      final home = defaultParts[LeafPart.art]!.center;
      canvas.translate(-home.dx, -home.dy);
      paintDayArt(canvas, day, ink: ink);
    case LeafPart.weather:
      final weather = sampleWeather(day);
      // The words stand after the picture, on whichever side that is.
      final way = language.isArabic ? -1.0 : 1.0;
      canvas.translate(-36 * way, 0);
      skyIcon(weather.sky).paint(canvas, 28);
      var x = 20.0;
      void write(String words, double y, TextStyle look) {
        final text = leafText(words, look, language: language);
        text.paint(canvas, Offset(way > 0 ? x : -x - text.width, y));
        if (y < 0) x += text.width;
      }

      final high = language.digits('${weather.high}°');
      write(high, -16, _plain(language, 14, ink, 750));
      final low = language.digits(' / ${weather.low}°');
      write(low, -16, _plain(language, 14, soft, 500));
      x = 20;
      write(sampleCity(language), 2, _plain(language, 9.5, soft, 500));
    case LeafPart.sunrise || LeafPart.sunset:
      final weather = sampleWeather(day);
      final rising = part == LeafPart.sunrise;
      canvas.translate(0, -7);
      (rising ? CuteIcon.sunrise : CuteIcon.sunset).paint(canvas, 27);
      final time = leafText(
        language.clock(rising ? weather.sunrise : weather.sunset),
        _plain(language, 9.5, soft, 600),
        language: language,
      );
      time.paint(canvas, Offset(-time.width / 2, 10));
    case _:
      final text = _partText(part, style.variant, day, ink, language);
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
      part,
      style.variant,
      day,
      const Color(0xFF000000),
      leaf.language,
    ).size,
  };
  return Rect.fromCenter(
    center: style.center,
    width: max(size.width, 40),
    height: max(size.height, 32),
  );
}

TextPainter _partText(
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
    Lettering.title.style(
      language,
      size,
      color: size < 20 ? ink.withValues(alpha: .7) : ink,
      height: .95,
      spacing: isNumber ? -5 : 0,
      italic: !isNumber || variant == 1,
    ),
    language: language,
  );
}

TextStyle _plain(Language language, double size, Color color, int weight) =>
    Lettering.plain
        .style(language, size, color: color, height: 1.2, weight: weight)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

/// [lift] is 1 while a piece is held above the page and 0 once it sticks.
void paintPiece(Canvas canvas, LeafPiece piece, {double lift = 0}) {
  if (piece is StrokePiece) {
    canvas.drawPath(
      ribbon(smooth(piece.points, steps: 4), piece.width, 1),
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
      paintWriting(canvas, piece, lift: lift);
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
