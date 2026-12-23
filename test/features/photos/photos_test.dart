import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/features/photos/data/photo_art.dart';
import 'package:dayleaf/features/photos/data/photo_desk.dart';
import 'package:dayleaf/features/photos/logic/photo_shelf.dart';
import 'package:dayleaf/features/photos/logic/sticker_press.dart';
import 'package:dayleaf/features/photos/logic/tape_frame.dart';
import 'package:dayleaf/features/planner/data/journal.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';

import '../../support/app.dart';

/// Red on the left and blue on the right, or a red circle on nothing.
Future<ui.Image> _picture({bool circle = false}) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final red = Paint()..color = const Color(0xFFFF0000);
  if (circle) {
    canvas.drawCircle(const Offset(100, 100), 90, red);
  } else {
    canvas
      ..drawRect(const Rect.fromLTWH(0, 0, 100, 200), red)
      ..drawRect(
        const Rect.fromLTWH(100, 0, 100, 200),
        Paint()..color = const Color(0xFF0000FF),
      );
  }
  return recorder.endRecording().toImage(200, 200);
}

Future<Uint8List> _png(ui.Image image) async => Uint8List.sublistView(
  (await image.toByteData(format: ui.ImageByteFormat.png))!,
);

Future<Color> _pixel(ui.Image image, double x, double y) async {
  final data = (await image.toByteData())!;
  final at =
      ((y * image.height).floor() * image.width + (x * image.width).floor()) *
      4;
  return Color.fromARGB(
    data.getUint8(at + 3),
    data.getUint8(at),
    data.getUint8(at + 1),
    data.getUint8(at + 2),
  );
}

void main() {
  setUpAll(loadFonts);

  test('a cut-out sticker has a white edge and a clear outside', () async {
    final sticker = await pressSticker(
      await _picture(circle: true),
      StickerFinish.classic,
      isCutOut: true,
    );
    expect(await _pixel(sticker, .5, .5), const Color(0xFFFF0000));
    expect((await _pixel(sticker, .02, .02)).a, 0);
    // The circle ends 5% from the side of the picture, then comes the edge.
    expect(await _pixel(sticker, .055, .5), const Color(0xFFFFFFFF));
  });

  test('every finish keeps the shape of the picture', () async {
    for (final finish in StickerFinish.values) {
      final sticker = await pressSticker(
        await _picture(circle: true),
        finish,
        isCutOut: true,
      );
      expect((await _pixel(sticker, .02, .02)).a, 0, reason: finish.name);
      expect((await _pixel(sticker, .5, .5)).a, 1, reason: finish.name);
    }
  });

  test('the tape is what shows in the window', () async {
    final photo = await _picture();
    const area = Rect.fromLTWH(-100, 0, 400, 400);
    Future<ui.Image> cut(Offset center, double angle) => cutTape(
      photo,
      photoArea: area,
      center: center,
      width: 90,
      angle: angle,
    );
    final left = await cut(const Offset(0, 200), 0);
    expect(await _pixel(left, .5, .5), const Color(0xFFFF0000));
    final middle = await cut(const Offset(100, 200), 0);
    expect(await _pixel(middle, .1, .5), const Color(0xFFFF0000));
    expect(await _pixel(middle, .9, .5), const Color(0xFF0000FF));
    final upright = await cut(const Offset(100, 200), pi / 2);
    expect(await _pixel(upright, .1, .1), const Color(0xFF0000FF));
    expect(await _pixel(upright, .9, .9), const Color(0xFFFF0000));
  });

  test('the window never leaves the photo', () {
    const photo = Rect.fromLTWH(20, 40, 300, 500);
    final random = Random(1);
    var frame = TapeFrame(photo.center, 200);
    for (var i = 0; i < 500; i++) {
      frame = frame.changed(
        photo,
        move: Offset(
          random.nextDouble() * 400 - 200,
          random.nextDouble() * 400 - 200,
        ),
        scale: .5 + random.nextDouble() * 1.4,
        turn: random.nextDouble() * 2 - 1,
      );
      for (final corner in frame.corners) {
        expect(photo.inflate(.01).contains(corner), isTrue);
      }
    }
  });

  group('from photo to page', () {
    late FakePhotoDesk desk;
    late MemoryStore store;

    Future<void> open(WidgetTester tester, String tool) async {
      store = MemoryStore(const Journal());
      await openApp(tester, store: store, photos: desk);
      await tester.tap(find.byTooltip('Decorate this page'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(tool));
      await tester.pumpAndSettle();
    }

    /// Pictures are made outside the test's own clock.
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 26; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 25)),
        );
        await tester.pump(const Duration(milliseconds: 60));
      }
      await tester.pumpAndSettle();
    }

    setUp(() async {
      desk = FakePhotoDesk(
        photo: await _png(await _picture()),
        subject: await _png(await _picture(circle: true)),
      );
    });

    testWidgets('a sticker is made, placed and saved', (tester) async {
      await open(tester, 'Stickers');
      await tester.tap(find.bySemanticsLabel('Make a sticker'));
      await tester.pumpAndSettle();
      expect(desk.isCameraOpen, isTrue);
      await tester.tap(find.byTooltip('Take a photo'));
      await settle(tester);
      expect(find.text('Classic'), findsOneWidget);
      expect(desk.isCameraOpen, isFalse);
      // The frame on the screen, in parts of the photo.
      expect(desk.near!.center.dx, closeTo(.5, .01));
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 900);
      await settle(tester);
      expect(find.text('Holographic'), findsOneWidget);
      await tester.tap(find.text('Create sticker'));
      await settle(tester);

      final art = store.saved!.art.single;
      expect(art.kind, PhotoArtKind.sticker);
      expect(desk.files.keys, [art.id]);
      expect(photoShelf[art.id], isNotNull);
      expect(find.bySemanticsLabel('Your sticker'), findsOneWidget);
      await tester.tap(find.byTooltip('Save page'));
      await tester.pumpAndSettle();
      final piece = store.saved!.pieces.values.single.single;
      expect((piece as StickerPiece).sticker, art.name);
    });

    testWidgets('without a subject the user decides', (tester) async {
      desk.subject = null;
      await open(tester, 'Stickers');
      await tester.tap(find.bySemanticsLabel('Make a sticker'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Take a photo'));
      await settle(tester);
      expect(find.textContaining('Nothing stands out'), findsOneWidget);
      expect(find.text('Classic'), findsNothing);
      await tester.tap(find.text('Try again'));
      await settle(tester);
      await tester.tap(find.byTooltip('Take a photo'));
      await settle(tester);
      await tester.tap(find.text('Use the whole photo'));
      await settle(tester);
      expect(find.text('Classic'), findsOneWidget);
      // Back from there, the camera is on again.
      await tester.tap(find.byTooltip('Back'));
      await settle(tester);
      expect(desk.isCameraOpen, isTrue);
      expect(find.byType(Texture), findsOneWidget);
    });

    testWidgets('a cutter that fails says why', (tester) async {
      desk.cutProblem = const PhotoProblem(PhotoTrouble.cutFailed, 'Vision 9');
      await open(tester, 'Stickers');
      await tester.tap(find.bySemanticsLabel('Make a sticker'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Take a photo'));
      await settle(tester);
      expect(find.textContaining('Vision 9'), findsOneWidget);
    });

    for (final fromLibrary in [false, true]) {
      testWidgets('a tape is cut and laid, library: $fromLibrary', (
        tester,
      ) async {
        await open(tester, 'Washi');
        await tester.tap(find.bySemanticsLabel('Make a tape'));
        await tester.pumpAndSettle();
        if (fromLibrary) {
          await tester.tap(find.byTooltip('Choose a photo'));
          await settle(tester);
        }
        await tester.tap(find.byTooltip('Make tape'));
        await settle(tester);
        expect(desk.isCameraOpen, isFalse);
        expect(store.saved!.art.single.kind, PhotoArtKind.washi);
        await tester.tap(find.byTooltip('Save page'));
        await tester.pumpAndSettle();
        final piece = store.saved!.pieces.values.single.single as TapePiece;
        expect(piece.washi, store.saved!.art.single.name);
      });
    }

    testWidgets('a camera that does not open is explained', (tester) async {
      desk.cameraProblem = const PhotoProblem(PhotoTrouble.cameraClosed);
      await open(tester, 'Stickers');
      await tester.tap(find.bySemanticsLabel('Make a sticker'));
      await settle(tester);
      expect(find.textContaining('The camera did not open.'), findsOneWidget);
      await tester.tap(find.text('Choose a photo'));
      await settle(tester);
      expect(find.text('Classic'), findsOneWidget);
    });

    testWidgets('without its own camera the phone\'s is used', (tester) async {
      desk.cameraProblem = NoLiveCamera();
      await open(tester, 'Stickers');
      await tester.tap(find.bySemanticsLabel('Make a sticker'));
      await settle(tester);
      await tester.tap(find.text('Take a photo'));
      await settle(tester);
      expect(find.text('Classic'), findsOneWidget);
    });

    for (final size in const [
      Size(320, 568),
      Size(852, 393),
      Size(834, 1194),
    ]) {
      testWidgets('the camera fits $size', (tester) async {
        desk.subject = null;
        await open(tester, 'Stickers');
        await tester.tap(find.bySemanticsLabel('Make a sticker'));
        await tester.pumpAndSettle();
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Take a photo'));
        await settle(tester);
        expect(find.textContaining('Nothing stands out'), findsOneWidget);
      });
    }
  });
}
