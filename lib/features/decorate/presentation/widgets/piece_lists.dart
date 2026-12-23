import 'dart:async';

import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/decorate/logic/leaf_editor.dart';
import 'package:dayleaf/features/decorate/presentation/widgets/tool_panel.dart';
import 'package:dayleaf/features/leaf/art/photo_pieces.dart';
import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/features/leaf/presentation/paper_note.dart';
import 'package:dayleaf/features/photos/data/photo_art.dart';
import 'package:dayleaf/features/photos/presentation/make_art.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';

/// A way to make one, then the user's own, then the drawn ones.
class StickerList extends StatelessWidget {
  const StickerList({
    super.key,
    required this.editor,
    required this.model,
    required this.bottom,
  });

  final LeafEditor editor;
  final JournalModel model;
  final double bottom;

  void _add(String sticker) {
    final count = editor.pieces.length;
    editor.add(
      StickerPiece(
        sticker: sticker,
        place: Placement(
          spotFor(count),
          scale: 1.1,
          angle: count.isEven ? -.1 : .1,
        ),
      ),
    );
  }

  Future<void> _make(BuildContext context) async {
    final art = await makeArt(context, model.photos, PhotoArtKind.sticker);
    if (art == null) return;
    unawaited(model.addArt(art));
    _add(art.name);
  }

  @override
  Widget build(BuildContext context) => GridView(
    padding: EdgeInsets.only(bottom: bottom + 20),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 96,
    ),
    children: [
      _MakeTile(label: context.words.makeSticker, onTap: () => _make(context)),
      for (final art in model.artOf(PhotoArtKind.sticker))
        _Swatch(
          name: art.name,
          label: context.words.yourSticker,
          onTap: () => _add(art.name),
          onHold: () => _askToRemove(context, model, art),
          width: 108,
          paint: (canvas) => paintStickerNamed(canvas, art.name),
        ),
      for (final sticker in context.kit.stickers)
        _Swatch(
          name: sticker.name,
          label: context.words.stickerName(sticker.name),
          onTap: () => _add(sticker.name),
          width: stickerSize * 1.2,
          paint: (canvas) => paintSticker(canvas, sticker),
        ),
    ],
  );
}

class TapeList extends StatelessWidget {
  const TapeList({
    super.key,
    required this.editor,
    required this.model,
    required this.bottom,
  });

  final LeafEditor editor;
  final JournalModel model;
  final double bottom;

  Future<void> _make(BuildContext context) async {
    final art = await makeArt(context, model.photos, PhotoArtKind.washi);
    if (art == null) return;
    unawaited(model.addArt(art));
    editor.pickWashi(art.name);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      PanelHint(context.words.tapeHint),
      Expanded(
        child: GridView(
          padding: EdgeInsets.only(top: 10, bottom: bottom + 20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisExtent: 50,
            mainAxisSpacing: 6,
            crossAxisSpacing: 10,
          ),
          children: [
            _MakeTile(
              label: context.words.makeTape,
              onTap: () => _make(context),
            ),
            for (final art in model.artOf(PhotoArtKind.washi))
              _tape(
                art.name,
                context.words.yourTape,
                onHold: () => _askToRemove(context, model, art),
              ),
            for (final washi in context.kit.tapes)
              _tape(washi.name, context.words.tapeName(washi.name)),
          ],
        ),
      ),
    ],
  );

  Widget _tape(String name, String label, {VoidCallback? onHold}) => _Swatch(
    name: name,
    label: label,
    selected: name == editor.washi,
    onTap: () => editor.pickWashi(name),
    onHold: onHold,
    width: 148,
    paint: (canvas) => paintTapeNamed(canvas, name, 130),
  );
}

Future<void> _askToRemove(
  BuildContext context,
  JournalModel model,
  PhotoArt art,
) async {
  final remove = await askOnPaper(
    context,
    icon: CuteIcon.trash,
    title: context.words.removeFromListTitle,
    body: context.words.removeFromListBody,
    yes: context.words.remove,
    no: context.words.keepIt,
  );
  if (remove) await model.removeArt(art);
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.name,
    required this.label,
    required this.onTap,
    required this.width,
    required this.paint,
    this.onHold,
    this.selected = false,
  });

  final String name;
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onHold;
  final bool selected;

  /// The width that has to fit.
  final double width;
  final void Function(Canvas) paint;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onHold,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: context.colors.ink.withAlpha(selected ? 0xFF : 0),
            width: 2,
          ),
        ),
        child: CustomPaint(
          size: Size.infinite,
          painter: _SwatchPainter(name, paint, width),
        ),
      ),
    ),
  );
}

class _SwatchPainter extends CustomPainter {
  _SwatchPainter(this.name, this.draw, this.width);

  final String name;
  final void Function(Canvas) draw;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.width / width);
    draw(canvas);
  }

  @override
  bool shouldRepaint(_SwatchPainter old) => old.name != name;
}

/// A dashed tile with a camera.
class _MakeTile extends StatelessWidget {
  const _MakeTile({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: Padding(
      padding: const EdgeInsets.all(5),
      child: CustomPaint(
        painter: _DashPainter(context.colors.soft),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: const Center(child: CuteIconView(CuteIcon.camera, size: 34)),
          ),
        ),
      ),
    ),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(16),
        ).deflate(1),
      );
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    final line = edge.computeMetrics().single;
    final count = (line.length / 9).round();
    for (var i = 0; i < count; i++) {
      final from = line.length * i / count;
      canvas.drawPath(line.extractPath(from, from + 4.5), pen);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
