import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/features/decorate/logic/leaf_editor.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/planner/data/journal.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';

import '../../support/app.dart';

const _today = '2026-07-21';

void main() {
  setUpAll(loadFonts);

  test('words from before the looks are read as they were', () {
    LeafPiece read(bool hand) => LeafPiece.fromJson({
      'type': 'text',
      'text': 'Pack!',
      'color': 0xFFD9482B,
      'hand': hand,
      ...const Placement(Offset(10, 20)).toJson(),
    });
    final brush = read(true) as TextPiece;
    expect(brush.letters, TextLetters.brush);
    expect(brush.look, TextLook.plain);
    expect(brush.color, 0xFFD9482B);
    expect((read(false) as TextPiece).letters, TextLetters.serif);
  });

  test('every look comes back from the device', () {
    for (final letters in TextLetters.values) {
      for (final look in TextLook.values) {
        final piece = TextPiece(
          text: 'صباح الخير',
          color: 0xFF112233,
          letters: letters,
          look: look,
          edge: 0xFF445566,
          edgeWidth: 1.5,
          place: const Placement(Offset(90, 200), scale: 1.4, angle: .3),
        );
        final back = LeafPiece.fromJson(piece.toJson());
        expect(back.toJson(), piece.toJson());
        final size = pieceSize(piece);
        expect(size.width, greaterThan(20));
        expect(size.height, greaterThan(20));
      }
    }
  });

  test('writing is one step to undo, and nothing when it is taken back', () {
    final editor = LeafEditor(const []);
    const start = TextPiece(text: 'H', place: Placement(Offset(100, 100)));
    editor
      ..tool = DecorateTool.text
      ..write(start)
      ..write(start.copyWith(text: 'Hi'))
      ..write(start.copyWith(text: 'Hi!'));
    expect((editor.pieces.single as TextPiece).text, 'Hi!');
    expect(editor.isChanged, isTrue);
    editor.undo();
    expect(editor.pieces, isEmpty);
    editor.redo();
    expect((editor.pieces.single as TextPiece).text, 'Hi!');
    editor.undo();

    editor
      ..write(start)
      ..write(start.copyWith(text: ''));
    expect(editor.pieces, isEmpty);
    expect(editor.isChanged, isFalse);
    expect(editor.canUndo, isFalse);
  });

  testWidgets('words show on the page while they are written', (tester) async {
    final semantics = tester.ensureSemantics();
    final store = await openApp(tester, store: MemoryStore(const Journal()));
    Future<void> press(Finder what) async {
      await tester.tap(what);
      await tester.pumpAndSettle();
    }

    await press(find.byTooltip('Decorate this page'));
    await press(find.text('Text'));
    await tester.enterText(find.byType(TextField), 'Beach');
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Page to decorate, 1 piece'), findsOneWidget);
    await press(find.bySemanticsLabel('Poster'));
    await press(find.bySemanticsLabel('Outline').first);
    await press(find.bySemanticsLabel('Thick brush'));
    // Further along the colours of the letters.
    await tester.drag(
      find.bySemanticsLabel('Orange').first,
      const Offset(-240, 0),
    );
    await tester.pumpAndSettle();
    await press(find.bySemanticsLabel('Navy').first);
    await press(find.text('Done'));
    // The next words are a piece of their own, in the same look.
    await tester.enterText(find.byType(TextField), 'Sun');
    await tester.pumpAndSettle();
    await press(find.byTooltip('Save page'));

    final pieces = store.saved!.pieces[_today]!.cast<TextPiece>();
    expect([for (final piece in pieces) piece.text], ['Beach', 'Sun']);
    for (final piece in pieces) {
      expect(piece.letters, TextLetters.poster);
      expect(piece.look, TextLook.outline);
      expect(piece.edgeWidth, 5);
      expect(piece.color, 0xFF2A4470);
    }
    semantics.dispose();
  });

  testWidgets('yellow words can be read on their tape', (tester) async {
    final semantics = tester.ensureSemantics();
    final store = await openApp(tester, store: MemoryStore(const Journal()));
    Future<void> press(Finder what) async {
      await tester.tap(what);
      await tester.pumpAndSettle();
    }

    await press(find.byTooltip('Decorate this page'));
    await press(find.text('Text'));
    await tester.enterText(find.byType(TextField), 'Sun');
    await tester.pumpAndSettle();
    await press(find.bySemanticsLabel('Yellow'));
    await press(find.bySemanticsLabel('On tape'));
    await press(find.byTooltip('Save page'));
    final piece = store.saved!.pieces[_today]!.single as TextPiece;
    expect(piece.look, TextLook.tape);
    expect(piece.edge, isNot(piece.color));
    semantics.dispose();
  });

  testWidgets('any other colour can be mixed', (tester) async {
    final semantics = tester.ensureSemantics();
    final store = await openApp(tester, store: MemoryStore(const Journal()));
    Future<void> press(Finder what) async {
      await tester.tap(what);
      await tester.pumpAndSettle();
    }

    await press(find.byTooltip('Decorate this page'));
    await press(find.text('Text'));
    await tester.enterText(find.byType(TextField), 'Sun');
    await tester.pumpAndSettle();
    await press(find.bySemanticsLabel('Any colour'));
    final tones = tester.getRect(find.bySemanticsLabel('Tone'));
    await tester.tapAt(tones.center);
    await tester.pumpAndSettle();
    await press(find.text('Use it'));
    await press(find.byTooltip('Save page'));
    final piece = store.saved!.pieces[_today]!.single as TextPiece;
    // The middle of the tones.
    expect(HSVColor.fromColor(Color(piece.color)).hue, closeTo(180, 6));
    semantics.dispose();
  });
}
