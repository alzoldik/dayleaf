import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/features/decorate/presentation/widgets/leaf_board.dart';
import 'package:dayleaf/features/planner/data/journal.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/tear/presentation/tear_pad.dart';

import '../../support/app.dart';

Future<void> _tearPage(WidgetTester tester) async {
  await tester.timedDrag(
    find.byType(TearPad),
    const Offset(20, -220),
    const Duration(milliseconds: 260),
  );
  await tester.pumpAndSettle();
}

/// How much of something can be seen, from 0 to 1.
double _shown(WidgetTester tester, Finder finder) {
  var shown = 1.0;
  tester.element(finder).visitAncestorElements((above) {
    shown *= switch (above.widget) {
      Opacity(:final opacity) => opacity,
      FadeTransition(:final opacity) => opacity.value,
      _ => 1,
    };
    return true;
  });
  return shown;
}

void main() {
  setUpAll(loadFonts);

  for (final size in const [
    Size(430, 932),
    Size(375, 667),
    Size(320, 568),
    Size(834, 1194),
    Size(1194, 834),
    Size(852, 393),
  ]) {
    testWidgets('every screen fits ${size.width}×${size.height}', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await openApp(tester, size: size);
      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
      expect(find.text('Week 30'), findsOneWidget);
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Day'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Decorate this page'));
      await tester.pumpAndSettle();
      for (final tool in ['Text', 'Washi', 'Draw', 'Stickers']) {
        await tester.tap(find.text(tool));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Customize pages'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add an event'));
      await tester.pumpAndSettle();
    });
  }

  testWidgets('tearing a page shows the next day', (tester) async {
    await openApp(tester);
    expect(find.text('Haircut'), findsOneWidget);
    await _tearPage(tester);
    expect(find.text('Haircut'), findsNothing);
    expect(find.text('Morning run'), findsOneWidget);
    await tester.tap(find.text('Back to today'));
    await tester.pumpAndSettle();
    expect(find.text('Haircut'), findsOneWidget);
  });

  testWidgets('the tasks of a torn page do not light up again', (tester) async {
    await openApp(tester);
    final task = find.text('Haircut');
    expect(_shown(tester, task), 1);
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(TearPad)),
    );
    for (var i = 0; i < 14; i++) {
      await finger.moveBy(const Offset(2, -16));
      await tester.pump(const Duration(milliseconds: 16));
    }
    var before = _shown(tester, task);
    expect(before, lessThan(.3));
    await finger.up();
    for (var i = 0; i < 40 && task.evaluate().isNotEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (task.evaluate().isEmpty) break;
      final now = _shown(tester, task);
      expect(now, lessThanOrEqualTo(before));
      before = now;
    }
    expect(task, findsNothing);
    await tester.pumpAndSettle();
    expect(_shown(tester, find.text('Morning run')), 1);
  });

  testWidgets('with reduced motion the page changes at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await openApp(tester);
    await _tearPage(tester);
    expect(find.text('Morning run'), findsOneWidget);
  });

  testWidgets('an event is added, changed and deleted', (tester) async {
    final store = await openApp(tester, store: MemoryStore(const Journal()));
    await tester.tap(find.byTooltip('Add an event'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Dentist');
    await tester.pump();
    await tester.tap(find.text('Add to day'));
    await tester.pumpAndSettle();
    expect(find.text('Dentist'), findsOneWidget);

    await tester.tap(find.text('Dentist'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Doctor');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(store.saved!.events.single.title, 'Doctor');

    await tester.tap(find.text('Doctor'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(store.saved!.events, hasLength(1));
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(store.saved!.events, isEmpty);
  });

  testWidgets('a decorated page is saved only when asked', (tester) async {
    final store = await openApp(tester, store: MemoryStore(const Journal()));
    Future<void> decorate() async {
      await tester.tap(find.byTooltip('Decorate this page'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Washi'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(LeafBoard), const Offset(120, 0));
      await tester.pumpAndSettle();
    }

    await decorate();
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(store.saved!.pieces, isEmpty);

    await decorate();
    await tester.tap(find.byTooltip('Save page'));
    await tester.pumpAndSettle();
    expect(store.saved!.pieces['2026-07-21']!.single, isA<TapePiece>());
  });

  testWidgets('colour, paper and layout are saved together', (tester) async {
    final store = await openApp(tester, store: MemoryStore(const Journal()));
    await tester.tap(find.byTooltip('Customize pages'));
    await tester.pumpAndSettle();
    await _tearPage(tester);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await _tearPage(tester);
    expect(store.saved!.style.color, LeafColor.rice);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weather'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hide'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final style = store.saved!.style;
    expect(style.color, LeafColor.petal);
    expect(style.paper, LeafPaper.ruled);
    expect(style[LeafPart.weather].visible, isFalse);
  });

  testWidgets('a change that cannot be saved is reported', (tester) async {
    final store = MemoryStore(const Journal())..fails = true;
    await openApp(tester, store: store);
    await tester.tap(find.byTooltip('Add an event'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Dentist');
    await tester.pump();
    await tester.tap(find.text('Add to day'));
    await tester.pumpAndSettle();
    expect(find.textContaining('could not be saved'), findsOneWidget);
  });
}
