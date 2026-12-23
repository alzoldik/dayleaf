import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/features/decorate/logic/grip.dart';
import 'package:dayleaf/features/decorate/logic/leaf_editor.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';

const _heart = StickerPiece(
  sticker: 'heart',
  place: Placement(Offset(100, 100)),
);

void main() {
  test('one touch is one step to undo', () {
    final editor = LeafEditor(const [_heart])
      ..touchStart(const Offset(100, 100), fingers: 1)
      ..touchMove(const Offset(120, 100))
      ..touchMove(const Offset(160, 140))
      ..touchEnd(fingersLeft: 0);
    expect(editor.selected!.place.center, const Offset(160, 140));
    expect(editor.isChanged, isTrue);
    editor.undo();
    expect(editor.pieces.single, _heart);
    expect(editor.isChanged, isFalse);
    expect(editor.canUndo, isFalse);
    editor.redo();
    expect(
      (editor.pieces.single as StickerPiece).place.center,
      const Offset(160, 140),
    );
  });

  test('two fingers size and turn, still as one step', () {
    final editor = LeafEditor(const [_heart])
      ..touchStart(const Offset(100, 100), fingers: 1)
      ..touchMove(const Offset(110, 100))
      ..touchEnd(fingersLeft: 1)
      ..touchStart(const Offset(110, 100), fingers: 2)
      ..touchMove(const Offset(110, 100), scale: 2, turn: .5)
      ..touchEnd(fingersLeft: 0);
    expect(editor.selected!.place.scale, 2);
    expect(editor.selected!.place.angle, closeTo(.5, .001));
    editor.undo();
    expect(editor.canUndo, isFalse);
  });

  test('dragging lays tape, but a slip of the finger does not', () {
    final editor = LeafEditor(const [])
      ..tool = DecorateTool.washi
      ..touchStart(const Offset(40, 200), fingers: 1)
      ..touchMove(const Offset(240, 200))
      ..touchEnd(fingersLeft: 0);
    expect((editor.pieces.single as TapePiece).length, 200);

    editor
      ..touchStart(const Offset(40, 60), fingers: 1)
      ..touchMove(const Offset(48, 60))
      ..touchEnd(fingersLeft: 0);
    expect(editor.pieces, hasLength(1));
  });

  test('a tape starts right beside another, and over a sticker', () {
    final editor = LeafEditor(const [_heart])..tool = DecorateTool.washi;
    for (final y in [100.0, 110.0, 120.0]) {
      editor
        ..touchStart(Offset(90, y), fingers: 1)
        ..touchMove(Offset(280, y))
        ..touchEnd(fingersLeft: 0);
    }
    expect(editor.pieces.whereType<TapePiece>(), hasLength(3));
    expect(editor.pieces.first, _heart);
  });

  test('a tape moves once it is picked', () {
    final editor = LeafEditor(const [])
      ..tool = DecorateTool.washi
      ..pickWashi('fern');
    final from = editor.selected!.place.center;
    editor
      ..touchStart(from, fingers: 1)
      ..touchMove(from + const Offset(30, 40))
      ..touchEnd(fingersLeft: 0);
    expect(editor.pieces, hasLength(1));
    expect(editor.selected!.place.center, from + const Offset(30, 40));
  });

  test('picking from the list adds a tape, then changes its pattern', () {
    final editor = LeafEditor(const [])
      ..tool = DecorateTool.washi
      ..pickWashi('fern')
      ..pickWashi('dots');
    expect((editor.pieces.single as TapePiece).washi, 'dots');
    editor.undo();
    expect((editor.pieces.single as TapePiece).washi, 'fern');
  });

  test('two fingers on an empty page leave nothing behind', () {
    final editor = LeafEditor(const [])
      ..tool = DecorateTool.washi
      ..touchStart(const Offset(100, 200), fingers: 1)
      ..touchMove(const Offset(104, 200))
      ..touchEnd(fingersLeft: 1)
      ..touchStart(const Offset(150, 200), fingers: 2)
      ..touchMove(const Offset(150, 200), scale: 3)
      ..touchEnd(fingersLeft: 1)
      ..touchStart(const Offset(150, 200), fingers: 1)
      ..touchMove(const Offset(250, 200))
      ..touchEnd(fingersLeft: 0);
    expect(editor.pieces, isEmpty);
    expect(editor.canUndo, isFalse);
  });

  test('tape drawn from right to left is not upside down', () {
    final tape = tapeBetween(
      'dots',
      const Offset(200, 100),
      const Offset(50, 90),
    );
    expect(tape.place.angle.abs(), lessThan(pi / 2));
  });

  test('the eraser takes only drawn lines', () {
    final editor = LeafEditor(const [_heart])
      ..tool = DecorateTool.draw
      ..touchStart(const Offset(80, 100), fingers: 1)
      ..touchMove(const Offset(120, 100))
      ..touchEnd(fingersLeft: 0);
    expect(editor.pieces, hasLength(2));
    editor
      ..setBrush(erase: true)
      ..tap(const Offset(100, 100));
    expect(editor.pieces, [_heart]);
  });

  test('pieces stay within reach and of a usable size', () {
    final editor = LeafEditor(const [_heart])
      ..touchStart(const Offset(100, 100), fingers: 1)
      ..touchMove(const Offset(-900, 2000), scale: 90)
      ..touchEnd(fingersLeft: 0);
    expect(editor.selected!.place.center, const Offset(0, 316));
    expect(editor.selected!.place.scale, 3.2);
  });
}
