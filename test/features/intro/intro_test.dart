import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/features/intro/presentation/intro.dart';
import 'package:dayleaf/features/planner/data/journal.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/tear/presentation/tear_pad.dart';

import '../../support/app.dart';

const _today = '2026-07-21';

/// The scene never stands still, so it cannot settle.
Future<void> _play(WidgetTester tester, int milliseconds) async {
  for (var i = 0; i < milliseconds; i += 40) {
    await tester.pump(const Duration(milliseconds: 40));
  }
}

Future<void> _press(WidgetTester tester, String text, int milliseconds) async {
  await tester.tap(find.text(text));
  await _play(tester, milliseconds);
}

Future<void> _open(WidgetTester tester, MemoryStore store, {Size? size}) async {
  await openApp(
    tester,
    size: size ?? const Size(430, 932),
    store: store,
    settle: false,
  );
  await _play(tester, 1400);
}

Future<void> _toDecorate(WidgetTester tester) async {
  await _press(tester, 'Start', 2200);
  await _press(tester, 'Tear it for me', 1600);
  await _press(tester, 'Next', 3400);
}

void main() {
  setUpAll(loadFonts);

  testWidgets('what the user makes in it is on their page after', (
    tester,
  ) async {
    final store = MemoryStore.fresh();
    await _open(tester, store);
    await _press(tester, 'Start', 2200);

    // Pulled by hand, as the words ask.
    await tester.timedDrag(
      find.byType(TearPad).last,
      const Offset(20, -200),
      const Duration(milliseconds: 260),
    );
    await _play(tester, 1600);
    expect(find.text('Hello, today'), findsOneWidget);

    await _press(tester, 'Next', 3400);
    await tester.tapAt(tester.getCenter(find.byType(TearPad).last));
    await _play(tester, 1000);
    await _press(tester, 'Next', 1600);
    await tester.tap(find.bySemanticsLabel('Moss paper'));
    await _play(tester, 800);
    expect(store.saved, isNull);
    await tester.tap(find.text('Open my calendar'));
    await tester.pumpAndSettle();

    expect(find.byType(Intro), findsNothing);
    expect(find.text('Haircut'), findsOneWidget);
    final saved = store.saved!;
    expect(saved.introSeen, isTrue);
    expect(saved.style.color, LeafColor.moss);
    final pieces = saved.pieces[_today]!;
    expect(pieces.whereType<StickerPiece>(), hasLength(2));
    expect(pieces.whereType<TapePiece>(), hasLength(1));
    expect(pieces.whereType<StrokePiece>(), hasLength(1));
  });

  testWidgets('it can be skipped at every step and then stays away', (
    tester,
  ) async {
    const steps = [('Start', 300), ('Tear it for me', 300), ('Next', 700)];
    for (var skipAt = 0; skipAt <= steps.length; skipAt++) {
      final store = MemoryStore.fresh();
      await _open(tester, store);
      for (final (i, (text, _)) in steps.take(skipAt).indexed) {
        // The last press before skipping is left in the middle of its movement.
        final isLast = i == skipAt - 1;
        await _press(tester, text, isLast ? steps[i].$2 : 2200);
      }
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.byType(Intro), findsNothing, reason: 'step $skipAt');
      expect(store.saved!.introSeen, isTrue);
      expect(store.saved!.pieces[_today], isNull);
      await tester.pumpWidget(const SizedBox());

      await openApp(tester, store: store);
      expect(find.byType(Intro), findsNothing);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('someone who has the app already keeps their pages', (
    tester,
  ) async {
    const mine = StickerPiece(
      sticker: 'cake',
      place: Placement(Offset(90, 90)),
    );
    final old = const Journal(
      pieces: {
        _today: [mine],
      },
    ).toJson()..remove('introSeen');
    final store = MemoryStore.fresh()..saved = Journal.fromJson(old);
    await _open(tester, store);
    expect(find.byType(Intro), findsOneWidget);
    await _toDecorate(tester);
    await _press(tester, 'Next', 1600);
    await tester.tap(find.text('Open my calendar'));
    await tester.pumpAndSettle();
    expect(store.saved!.introSeen, isTrue);
    expect(store.saved!.pieces[_today], hasLength(1));
  });

  testWidgets('it can be seen again and changes nothing by itself', (
    tester,
  ) async {
    final store = await openApp(tester, store: MemoryStore(const Journal()));
    await tester.tap(find.byTooltip('Customize pages'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show the introduction again'));
    await _play(tester, 1600);
    expect(find.byType(Intro), findsOneWidget);
    await _toDecorate(tester);
    await _press(tester, 'Next', 1600);
    await tester.tap(find.text('Open my calendar'));
    await tester.pumpAndSettle();
    expect(find.byType(Intro), findsNothing);
    expect(store.saved!.pieces, isEmpty);
    expect(store.saved!.style.toJson(), const Journal().style.toJson());
  });

  testWidgets('swiping goes through it both ways', (tester) async {
    final store = MemoryStore.fresh();
    await _open(tester, store);
    Future<void> swipe(
      double by, {
      Offset from = const Offset(215, 120),
    }) async {
      await tester.timedDragFrom(
        from,
        Offset(by, 0),
        const Duration(milliseconds: 200),
      );
      await _play(tester, 3400);
    }

    // There is nothing before the first scene.
    await swipe(200);
    expect(find.text('Start'), findsOneWidget);
    await swipe(-200);
    expect(find.text('Yesterday is done'), findsOneWidget);
    // On the pad a finger still tears.
    await tester.timedDrag(
      find.byType(TearPad).last,
      const Offset(-190, -30),
      const Duration(milliseconds: 220),
    );
    await _play(tester, 1600);
    expect(find.text('Hello, today'), findsOneWidget);
    await swipe(-200);
    expect(find.text('Make it yours'), findsOneWidget);
    await tester.tapAt(tester.getCenter(find.byType(TearPad).last));
    await _play(tester, 1000);
    await swipe(-200);
    expect(find.text('Pick your paper'), findsOneWidget);
    // The last step is only taken with the button.
    await swipe(-200);
    expect(find.byType(Intro), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Moss paper'));
    await _play(tester, 800);

    // All the way back, and on again: what was made is still there, once.
    for (final title in [
      'Make it yours',
      'Hello, today',
      'A page for every day',
    ]) {
      await swipe(200);
      expect(find.text(title), findsOneWidget);
    }
    await swipe(-200);
    expect(find.text('Yesterday is done'), findsOneWidget);
    await _press(tester, 'Tear it for me', 1600);
    await swipe(-200);
    await swipe(-200);
    await tester.tap(find.text('Open my calendar'));
    await tester.pumpAndSettle();
    expect(store.saved!.style.color, LeafColor.moss);
    final pieces = store.saved!.pieces[_today]!;
    expect(pieces.whereType<StickerPiece>(), hasLength(2));
    expect(pieces.whereType<TapePiece>(), hasLength(1));
  });

  testWidgets('a small pull lets go again', (tester) async {
    await _open(tester, MemoryStore.fresh());
    final finger = await tester.startGesture(const Offset(215, 120));
    for (var i = 0; i < 8; i++) {
      await finger.moveBy(const Offset(-8, 0));
      await tester.pump(const Duration(milliseconds: 60));
    }
    await finger.moveBy(Offset.zero);
    await tester.pump(const Duration(milliseconds: 300));
    await finger.up();
    await _play(tester, 1000);
    expect(find.text('Start'), findsOneWidget);
  });

  for (final size in const [
    Size(430, 932),
    Size(375, 667),
    Size(320, 568),
    Size(834, 1194),
    Size(1194, 834),
    Size(852, 393),
  ]) {
    testWidgets('it fits ${size.width}×${size.height}, large and still', (
      tester,
    ) async {
      tester.platformDispatcher
        ..textScaleFactorTestValue = 1.6
        ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
          disableAnimations: true,
        );
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await _open(tester, MemoryStore.fresh(), size: size);
      for (final text in [
        'Start',
        'Tear it for me',
        'Next',
        'Next',
        'Open my calendar',
      ]) {
        await tester.tap(find.text(text));
        await tester.pumpAndSettle();
      }
      expect(find.byType(Intro), findsNothing);
    });
  }
}
