import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/decorate/logic/grip.dart';
import 'package:dayleaf/features/decorate/logic/leaf_editor.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/leaf/presentation/still_pad.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';

/// The page being decorated. A held piece is lifted off the paper and drops back
/// when it is let go.
class LeafBoard extends StatefulWidget {
  const LeafBoard({
    super.key,
    required this.editor,
    required this.day,
    required this.style,
  });

  final LeafEditor editor;
  final DateTime day;
  final LeafStyle style;

  @override
  State<LeafBoard> createState() => _LeafBoardState();
}

class _LeafBoardState extends State<LeafBoard>
    with SingleTickerProviderStateMixin {
  late final _lift = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 130),
    reverseDuration: const Duration(milliseconds: 260),
  );

  /// The printed page, which does not change while decorating.
  late final ui.Picture _page = () {
    final recorder = ui.PictureRecorder();
    paintLeaf(Canvas(recorder), widget.day, widget.style, const []);
    return recorder.endRecording();
  }();

  int _count = 0;

  /// The piece that is up in the air, or on its way down.
  int? _lifted;

  /// Where the only finger went down. A drag is told of later, when the finger
  /// may have left the corner it took hold of.
  Offset? _down;
  int _fingers = 0;

  @override
  void initState() {
    super.initState();
    _count = widget.editor.pieces.length;
    widget.editor.addListener(_changed);
  }

  @override
  void dispose() {
    widget.editor.removeListener(_changed);
    _lift.dispose();
    _page.dispose();
    super.dispose();
  }

  void _changed() {
    final editor = widget.editor;
    final still = MediaQuery.disableAnimationsOf(context);
    if (editor.selectedIndex case final int index) _lifted = index;
    if (editor.isHolding && editor.selected != null) {
      still ? _lift.value = 1 : _lift.forward();
    } else {
      // A sticker that was just added falls onto the page.
      if (editor.pieces.length > _count && editor.selected != null && !still) {
        _lift.value = 1;
      }
      if (_lift.value > 0) {
        still ? _lift.value = 0 : _lift.reverse();
        HapticFeedback.lightImpact();
      }
    }
    _count = editor.pieces.length;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = constraints.maxWidth / leafSize.width;
      final editor = widget.editor;
      final selected = editor.selected;
      final trash = selected == null ? null : _trashSpot(selected) * scale;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Semantics(
              label: context.words.pageToDecorate(editor.pieces.length),
              child: Listener(
                onPointerDown: (event) =>
                    _down = _fingers++ == 0 ? event.localPosition : null,
                onPointerUp: (_) => _fingers--,
                onPointerCancel: (_) => _fingers--,
                child: GestureDetector(
                  dragStartBehavior: DragStartBehavior.down,
                  onTapUp: (details) =>
                      editor.tap(details.localPosition / scale),
                  onScaleStart: (details) {
                    editor.touchStart(
                      (_down ?? details.localFocalPoint) / scale,
                      fingers: details.pointerCount,
                    );
                    _down = null;
                  },
                  onScaleUpdate: (details) => editor.touchMove(
                    details.localFocalPoint / scale,
                    scale: details.scale,
                    turn: details.rotation,
                  ),
                  onScaleEnd: (details) =>
                      editor.touchEnd(fingersLeft: details.pointerCount),
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: StillPadPainter(
                        look: widget.style.look,
                        version: null,
                        repaint: Listenable.merge([editor, _lift]),
                        paintPage: _paint,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (trash != null && !editor.isHolding)
            Positioned(
              left: trash.dx - 22,
              top: trash.dy - 22,
              child: IconButton(
                onPressed: editor.removeSelected,
                tooltip: context.words.remove,
                constraints: const BoxConstraints.tightFor(
                  width: 44,
                  height: 44,
                ),
                icon: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.colors.card,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: context.colors.shadow.withAlpha(0x33),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(5),
                    child: CuteIconView(CuteIcon.trash, size: 24),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );

  /// Above the piece, but always on the page where it can be reached.
  Offset _trashSpot(PlacedPiece piece) {
    final size = pieceSize(piece) * piece.place.scale;
    final reach = piece is TapePiece ? 14.0 : size.height / 2;
    final above = piece.place.center - Offset(0, reach + 20);
    return Offset(
      above.dx.clamp(16.0, leafSize.width - 16),
      above.dy < 14 ? piece.place.center.dy + reach + 20 : above.dy,
    );
  }

  void _paint(Canvas canvas) {
    final editor = widget.editor;
    canvas
      ..drawPicture(_page)
      ..save()
      ..clipPath(leafOutline);
    for (final (i, piece) in editor.pieces.indexed) {
      final held = i == _lifted;
      paintPiece(
        canvas,
        piece,
        lift: held ? _lift.value : 0,
        on: widget.style.sheet.paper,
      );
    }
    canvas.restore();
    final selected = editor.selected;
    if (selected != null && !editor.isHolding) {
      final grip = gripOf(selected);
      final colors = widget.style.kit.colors;
      canvas
        ..drawCircle(
          grip,
          8,
          Paint()
            ..color = colors.shadow.withAlpha(0x40)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        )
        ..drawCircle(grip, 7, Paint()..color = colors.card)
        ..drawCircle(grip, 3.6, Paint()..color = colors.cloth);
    }
  }
}
