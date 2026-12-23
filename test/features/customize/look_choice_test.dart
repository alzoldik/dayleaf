import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/customize/presentation/look_step.dart';
import 'package:dayleaf/features/home/presentation/home_screen.dart';
import 'package:dayleaf/features/intro/presentation/intro.dart';
import 'package:dayleaf/features/planner/data/journal.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/planner/data/sample_journal.dart';
import 'package:dayleaf/features/tear/presentation/tear_pad.dart';
import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/shared/language.dart';

import '../../support/app.dart';

const _today = '2026-07-21';
const _mine = StickerPiece(sticker: 'cake', place: Placement(Offset(90, 90)));

Journal _with(Look look, {Language language = Language.english}) {
  final sample = sampleJournal(testToday, language);
  return sample.copyWith(style: sample.style.inLook(look));
}

Look _shownIn(WidgetTester tester, Finder where) => tester.element(where).look;

Future<void> _press(WidgetTester tester, Finder what) async {
  await tester.tap(what);
  await tester.pumpAndSettle();
}

/// The introduction never stands still, so it cannot settle.
Future<void> _play(WidgetTester tester, int milliseconds) async {
  for (var i = 0; i < milliseconds; i += 40) {
    await tester.pump(const Duration(milliseconds: 40));
  }
}

void main() {
  setUpAll(loadFonts);

  testWidgets('another calendar can be tried on, and is kept with Save', (
    tester,
  ) async {
    final store = MemoryStore(
      const Journal(
        style: LeafStyle(color: LeafColor.moss),
        pieces: {
          _today: [_mine],
        },
      ),
    );
    await openApp(tester, store: store);
    await _press(tester, find.byTooltip('Customize pages'));
    expect(find.text('Save'), findsNothing);
    await tester.tap(find.text('Dracula'));
    await tester.pump(const Duration(milliseconds: 300));
    // In the middle of it another one looks better.
    await _press(tester, find.text('Workshop'));
    expect(_shownIn(tester, find.byType(LookStep)), Look.workshop);
    expect(store.saved!.style.look, Look.garden);

    await _press(tester, find.text('Save'));
    expect(find.text('Next'), findsNothing);
    final Journal(:style, :pieces) = store.saved!;
    expect(style.look, Look.workshop);
    expect(style.color, LeafColor.rice);
    expect(pieces[_today], hasLength(1));
    expect(_shownIn(tester, find.byType(TearPad)), Look.workshop);
    await tester.pumpWidget(const SizedBox());

    await openApp(tester, store: MemoryStore(store.saved));
    expect(_shownIn(tester, find.byType(TearPad)), Look.workshop);
    // The first one has its paper back.
    await _press(tester, find.byTooltip('Customize pages'));
    await _press(tester, find.text('Garden'));
    await _press(tester, find.text('Next'));
    expect(find.bySemanticsLabel('Colour: Moss'), findsOneWidget);
  });

  testWidgets('what is not saved is taken off again', (tester) async {
    final store = MemoryStore(_with(Look.oldtime));
    await openApp(tester, store: store);
    await _press(tester, find.byTooltip('Customize pages'));
    await _press(tester, find.text('Dracula'));
    await _press(tester, find.byTooltip('Close'));
    expect(_shownIn(tester, find.byType(TearPad)), Look.oldtime);
    expect(store.saved!.style.look, Look.oldtime);
  });

  testWidgets('with reduced motion it changes at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await openApp(tester, store: MemoryStore(const Journal()));
    await _press(tester, find.byTooltip('Customize pages'));
    await tester.tap(find.text('Old Times'));
    await tester.pump();
    expect(_shownIn(tester, find.byType(LookStep)), Look.oldtime);
  });

  testWidgets('a new user chooses one before anything else', (tester) async {
    final store = MemoryStore.fresh();
    await openApp(tester, store: store, settle: false);
    await _play(tester, 1600);
    await tester.tap(find.text('Dracula'));
    await _play(tester, 800);
    expect(_shownIn(tester, find.text('Start')), Look.dracula);
    expect(store.saved, isNull);

    await tester.tap(find.text('Start'));
    await _play(tester, 2200);
    await tester.tap(find.text('Tear it for me'));
    await _play(tester, 1600);
    await tester.tap(find.text('Next'));
    await _play(tester, 3400);
    await tester.tap(find.text('Next'));
    await _play(tester, 1600);
    await tester.tap(find.bySemanticsLabel('Blood paper'));
    await _play(tester, 800);
    await _press(tester, find.text('Open my calendar'));
    expect(find.byType(Intro), findsNothing);
    final Journal(:style, :pieces) = store.saved!;
    expect(style.look, Look.dracula);
    expect(style.color, LeafColor.petal);
    // The guest is one of this calendar.
    expect(pieces[_today]!.whereType<StickerPiece>().single.sticker, 'fangs');
  });

  testWidgets('who skips keeps the calendar they chose', (tester) async {
    final store = MemoryStore.fresh();
    await openApp(tester, store: store, settle: false);
    await _play(tester, 1600);
    await tester.tap(find.text('Old Times'));
    await _play(tester, 200);
    await _press(tester, find.text('Skip'));
    expect(store.saved!.style.look, Look.oldtime);
    expect(_shownIn(tester, find.byType(TearPad)), Look.oldtime);
  });

  for (final look in Look.values.skip(1)) {
    for (final language in Language.values) {
      testWidgets('every screen fits as ${look.name}, ${language.name}', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.6;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await openApp(
          tester,
          size: const Size(375, 667),
          phone: language,
          store: MemoryStore(_with(look, language: language), language),
        );
        final words = tester.element(find.byType(HomeScreen)).words;
        for (final view in ['week', 'month', 'day']) {
          await _press(tester, find.text(words.viewName(view)));
        }
        await _press(tester, find.byTooltip(words.decoratePage));
        for (final tool in ['text', 'washi', 'draw', 'stickers']) {
          await _press(tester, find.text(words.toolName(tool)));
        }
        await _press(tester, find.byTooltip(words.close));
        await _press(tester, find.byTooltip(words.customizePages));
        for (final step in [words.next, words.next, words.next, words.save]) {
          await _press(tester, find.text(step));
        }
        await _press(tester, find.byTooltip(words.addEvent));
        expect(find.text(words.planHint), findsOneWidget);
      });
    }
  }
}
