import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/features/decorate/logic/grip.dart';
import 'package:dayleaf/features/decorate/logic/leaf_editor.dart';
import 'package:dayleaf/features/decorate/presentation/widgets/leaf_board.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/planner/data/journal.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';

import '../../support/app.dart';

const _heart = StickerPiece(
  sticker: 'heart',
  place: Placement(Offset(150, 150)),
);

final _board = find.byType(LeafBoard);

void main() {
  setUpAll(loadFonts);

  for (final size in const [Size(430, 932), Size(320, 568)]) {
    group('on ${size.width}×${size.height}', () {
      late LeafEditor editor;
      late double scale;

      Future<void> open(WidgetTester tester) async {
        final store = MemoryStore(
          const Journal(
            pieces: {
              '2026-07-21': [_heart],
            },
          ),
        );
        await openApp(tester, size: size, store: store);
        await tester.tap(find.byTooltip('Decorate this page'));
        await tester.pumpAndSettle();
        editor = tester.widget<LeafBoard>(_board).editor;
        scale = tester.getSize(_board).width / leafSize.width;
      }

      /// As a finger does it: the phone tells of only a few places on its way.
      Future<void> drag(WidgetTester tester, Offset from, Offset to) async {
        final start = tester.getTopLeft(_board) + from * scale;
        final finger = await tester.startGesture(start);
        for (var i = 1; i <= 4; i++) {
          await finger.moveTo(start + (to - from) * scale * (i / 4));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await finger.up();
        await tester.pumpAndSettle();
      }

      testWidgets('a piece stays under the finger', (tester) async {
        await open(tester);
        await drag(tester, const Offset(150, 150), const Offset(230, 190));
        final center = editor.selected!.place.center;
        expect(center.dx, closeTo(230, .1));
        expect(center.dy, closeTo(190, .1));
      });

      testWidgets('its corner is held from where it was touched', (
        tester,
      ) async {
        await open(tester);
        await tester.tapAt(
          tester.getTopLeft(_board) + const Offset(150, 150) * scale,
        );
        await tester.pumpAndSettle();
        final grip = gripOf(editor.selected!);
        await drag(tester, grip, grip + const Offset(50, 50));
        final piece = editor.selected!;
        expect(piece.place.center, _heart.place.center);
        expect(piece.place.scale, greaterThan(1.5));
        expect(
          (gripOf(piece) - grip - const Offset(50, 50)).distance,
          lessThan(1),
        );
      });

      testWidgets('tape and lines start where it went down', (tester) async {
        await open(tester);
        editor.tool = DecorateTool.washi;
        await tester.pumpAndSettle();
        await drag(tester, const Offset(40, 290), const Offset(200, 290));
        final tape = editor.pieces.last as TapePiece;
        expect(tape.length, closeTo(160, .1));
        expect(tape.place.center.dx, closeTo(120, .1));

        editor.tool = DecorateTool.draw;
        await tester.pumpAndSettle();
        await drag(tester, const Offset(40, 60), const Offset(140, 60));
        final line = editor.pieces.last as StrokePiece;
        expect(line.points.first.dx, closeTo(40, .1));
        expect(line.points.last.dx, closeTo(140, .1));
      });
    });
  }

  testWidgets('two fingers still size and turn', (tester) async {
    await openApp(
      tester,
      store: MemoryStore(
        const Journal(
          pieces: {
            '2026-07-21': [_heart],
          },
        ),
      ),
    );
    await tester.tap(find.byTooltip('Decorate this page'));
    await tester.pumpAndSettle();
    final editor = tester.widget<LeafBoard>(_board).editor;
    final scale = tester.getSize(_board).width / leafSize.width;
    final heart = tester.getTopLeft(_board) + _heart.place.center * scale;
    await tester.tapAt(heart);
    await tester.pumpAndSettle();
    final left = await tester.startGesture(heart - const Offset(30, 0));
    final right = await tester.startGesture(heart + const Offset(30, 0));
    for (var i = 1; i <= 6; i++) {
      await left.moveBy(const Offset(-5, 0));
      await right.moveBy(const Offset(5, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await left.up();
    // The finger that is left takes the piece along, without a jump.
    await tester.pump(const Duration(milliseconds: 16));
    final before = editor.selected!.place;
    for (var i = 0; i < 6; i++) {
      await right.moveBy(const Offset(0, 5));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await right.up();
    await tester.pumpAndSettle();
    final after = editor.selected!.place;
    expect(before.scale, closeTo(2, .05));
    expect(after.scale, before.scale);
    expect((after.center - before.center).distance * scale, closeTo(30, 6));
  });
}
