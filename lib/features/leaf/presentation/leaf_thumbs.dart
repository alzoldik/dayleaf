import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:dayleaf/features/leaf/art/done_stamp.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';

typedef _Key = (DateTime, LeafStyle, List<LeafPiece>, bool, int);

/// A picture of a page as it is now, with its stamp when the day is finished.
ui.Image drawLeaf(
  JournalModel model,
  DateTime day,
  int width, {
  LeafDetail detail = LeafDetail.full,
}) {
  final scale = width / leafSize.width;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(scale);
  paintLeaf(canvas, day, model.style, model.piecesOn(day), detail: detail);
  if (model.isFinished(day)) {
    paintDoneStamp(
      canvas,
      leafSize,
      look: model.style.look,
      language: model.style.language,
      small: detail == LeafDetail.thumb,
    );
  }
  final picture = recorder.endRecording();
  final image = picture.toImageSync(width, (leafSize.height * scale).ceil());
  picture.dispose();
  return image;
}

/// Small pictures of pages. A page has hundreds of brush lines, too many to draw
/// again for each day of a month while it scrolls.
class LeafThumbs {
  static const _limit = 260;

  final _images = <_Key, ui.Image>{};

  ui.Image of(JournalModel model, DateTime day, double pixelWidth) {
    final width = pixelWidth.ceil();
    final key = (
      day,
      model.style,
      model.piecesOn(day),
      model.isFinished(day),
      width,
    );
    final image =
        _images.remove(key) ??
        drawLeaf(model, day, width, detail: LeafDetail.thumb);
    // The last one used is last, so the first is the one to let go.
    _images[key] = image;
    if (_images.length > _limit) {
      _images.remove(_images.keys.first)!.dispose();
    }
    return image;
  }

  void dispose() {
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
  }
}

/// Where the small pages of one list are on the screen.
class LeafPlaces {
  LeafPlaces({required this.inAir, required this.ring});

  /// The pages that are on their way. Their places stay empty until they land.
  final ValueNotifier<Set<DateTime>> inAir;

  /// Draws the pencil line around the day the user is on.
  final Animation<double> ring;

  final _spots = <DateTime, BuildContext>{};

  Iterable<DateTime> get days => _spots.keys;

  Rect? of(DateTime day) {
    final box = _spots[day]?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void _enter(DateTime day, BuildContext spot) => _spots[day] = spot;

  void _leave(DateTime day, BuildContext spot) {
    if (identical(_spots[day], spot)) _spots.remove(day);
  }
}

/// A day as a small page. Tapping gives the place of the page on the screen.
class LeafThumb extends StatefulWidget {
  const LeafThumb({
    super.key,
    required this.model,
    required this.thumbs,
    required this.places,
    required this.day,
    required this.label,
    required this.onOpen,
    this.isToday = false,
    this.isPicked = false,
  });

  final JournalModel model;
  final LeafThumbs thumbs;
  final LeafPlaces places;
  final DateTime day;
  final String label;
  final bool isToday;

  /// Whether this is the day the user is on.
  final bool isPicked;
  final void Function(DateTime day, Rect from) onOpen;

  @override
  State<LeafThumb> createState() => _LeafThumbState();
}

class _LeafThumbState extends State<LeafThumb> {
  @override
  void initState() {
    super.initState();
    widget.places._enter(widget.day, context);
  }

  @override
  void didUpdateWidget(LeafThumb old) {
    super.didUpdateWidget(old);
    if (old.day == widget.day && old.places == widget.places) return;
    old.places._leave(old.day, context);
    widget.places._enter(widget.day, context);
  }

  @override
  void dispose() {
    widget.places._leave(widget.day, context);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: widget.isPicked,
    label: widget.label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        final place = widget.places.of(widget.day);
        if (place != null) widget.onOpen(widget.day, place);
      },
      child: AspectRatio(
        aspectRatio: leafSize.aspectRatio,
        child: CustomPaint(
          painter: _ThumbPainter(
            widget,
            MediaQuery.devicePixelRatioOf(context),
          ),
        ),
      ),
    ),
  );
}

class _ThumbPainter extends CustomPainter {
  _ThumbPainter(this.thumb, this.ratio)
    : style = thumb.model.style,
      pieces = thumb.model.piecesOn(thumb.day),
      isFinished = thumb.model.isFinished(thumb.day),
      super(
        repaint: Listenable.merge([
          thumb.places.inAir,
          if (thumb.isPicked) thumb.places.ring,
        ]),
      );

  final LeafThumb thumb;
  final double ratio;
  final LeafStyle style;
  final List<LeafPiece> pieces;
  final bool isFinished;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = style.kit.colors;
    final shape = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(3),
    );
    if (thumb.places.inAir.value.contains(thumb.day)) {
      canvas.drawRRect(shape, Paint()..color = colors.ink.withAlpha(0x12));
    } else {
      final image = thumb.thumbs.of(thumb.model, thumb.day, size.width * ratio);
      canvas
        ..drawRRect(
          shape.shift(const Offset(0, 1)),
          Paint()..color = colors.shadow.withAlpha(0x1F),
        )
        ..drawImageRect(
          image,
          Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
          Offset.zero & size,
          Paint()..filterQuality = FilterQuality.medium,
        );
      if (thumb.isPicked) _drawRing(canvas, size);
    }
    if (thumb.isToday) {
      canvas.drawRRect(
        shape.inflate(1.5),
        Paint()
          ..color = colors.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  void _drawRing(Canvas canvas, Size size) {
    final drawn = thumb.places.ring.value;
    if (drawn <= 0) return;
    canvas
      ..save()
      ..scale(size.width / leafSize.width);
    for (final line in _ring.computeMetrics()) {
      canvas.drawPath(
        line.extractPath(0, line.length * drawn),
        Paint()
          ..color = Color(style.sheet.isDark ? 0xFFA9D3F0 : 0xFF2F6FA8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 11
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();
  }

  /// Once around the number by hand: the ends pass each other.
  static final _ring = Path()
    ..moveTo(222, 48)
    ..cubicTo(150, 18, 58, 60, 54, 142)
    ..cubicTo(50, 222, 116, 252, 182, 248)
    ..cubicTo(252, 244, 296, 200, 290, 134)
    ..cubicTo(284, 74, 222, 34, 148, 46);

  @override
  bool shouldRepaint(_ThumbPainter old) =>
      old.thumb.day != thumb.day ||
      old.style != style ||
      old.pieces != pieces ||
      old.isFinished != isFinished ||
      old.thumb.isToday != thumb.isToday ||
      old.thumb.isPicked != thumb.isPicked ||
      old.ratio != ratio;
}
