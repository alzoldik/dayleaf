import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/features/home/presentation/widgets/event_card.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/data/journal.dart';
import 'package:dayleaf/features/planner/data/ready_task.dart';
import 'package:dayleaf/shared/language.dart';

import '../../support/app.dart';

Finder _tick(String title) => find.bySemanticsLabel('Tick off $title');

bool _isDone(WidgetTester tester, String title) => tester
    .widget<EventCard>(
      find.ancestor(of: find.text(title), matching: find.byType(EventCard)),
    )
    .isDone;

Future<void> _press(WidgetTester tester, Finder what) async {
  await tester.tap(what);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadFonts);

  final gym = DayEvent(
    id: 'gym',
    day: testToday,
    title: 'Gym',
    start: 600,
    end: 660,
    weekly: true,
  );

  testWidgets('a weekly task is done for one day only', (tester) async {
    final semantics = tester.ensureSemantics();
    final store = await openApp(
      tester,
      store: MemoryStore(Journal(events: [gym])),
    );
    await _press(tester, _tick('Gym'));
    expect(_isDone(tester, 'Gym'), isTrue);
    expect(store.saved!.events.single.done, {'2026-07-21'});

    await _press(tester, find.text('Week'));
    final done = [
      for (final card in tester.widgetList<EventCard>(find.byType(EventCard)))
        card.isDone,
    ];
    expect(done.first, isTrue);
    expect(done.skip(1), everyElement(isFalse));

    await _press(tester, find.text('Day'));
    await _press(tester, _tick('Gym'));
    expect(_isDone(tester, 'Gym'), isFalse);
    expect(store.saved!.events.single.done, isEmpty);
    semantics.dispose();
  });

  testWidgets('changing a task keeps what was ticked', (tester) async {
    final store = await openApp(
      tester,
      store: MemoryStore(
        Journal(events: [gym.ticked(testToday, isDone: true)]),
      ),
    );
    await _press(tester, find.text('Gym'));
    await tester.enterText(find.byType(TextField).first, 'Boxing');
    await tester.pump();
    await _press(tester, find.text('Save'));
    expect(store.saved!.events.single.title, 'Boxing');
    expect(store.saved!.events.single.done, {'2026-07-21'});
  });

  testWidgets('a suggestion fills the task and follows the language', (
    tester,
  ) async {
    final store = await openApp(tester, store: MemoryStore(const Journal()));
    await _press(tester, find.byTooltip('Add an event'));
    // Nobody is asked to write at once.
    expect(tester.testTextInput.isVisible, isFalse);
    await _press(tester, find.text('Work'));
    await _press(tester, find.text('Study'));
    await _press(tester, find.text('Add to day'));
    final event = store.saved!.events.single;
    expect(event.ready, ReadyTask.study);
    expect(event.tint, ReadyTask.study.tint);
    expect(event.end - event.start, ReadyTask.study.minutes);
    await tester.pumpWidget(const SizedBox());

    final arabic = store.saved!.copyWith(language: Language.arabic);
    await openApp(tester, store: MemoryStore(arabic));
    expect(find.text('مذاكرة'), findsOneWidget);
  });

  testWidgets('another name makes a suggestion the user’s own', (tester) async {
    final store = await openApp(tester, store: MemoryStore(const Journal()));
    await _press(tester, find.byTooltip('Add an event'));
    await _press(tester, find.text('Gym'));
    await tester.enterText(find.byType(TextField).first, 'Gym with Sam');
    await tester.pump();
    await _press(tester, find.text('Add to day'));
    expect(store.saved!.events.single.ready, isNull);
    expect(store.saved!.events.single.title, 'Gym with Sam');

    // It is offered first the next time.
    await _press(tester, find.byTooltip('Add an event'));
    expect(find.text('Yours'), findsOneWidget);
    await _press(tester, find.text('Gym with Sam').last);
    await _press(tester, find.text('Add to day'));
    expect(store.saved!.events, hasLength(2));
  });

  testWidgets('samples are not offered as the user’s own', (tester) async {
    await openApp(tester);
    await _press(tester, find.byTooltip('Add an event'));
    expect(find.text('Yours'), findsNothing);
  });

  for (final size in const [Size(320, 568), Size(852, 393)]) {
    testWidgets('saving stays in reach on ${size.width}×${size.height}', (
      tester,
    ) async {
      final store = await openApp(
        tester,
        size: size,
        store: MemoryStore(const Journal()),
      );
      await _press(tester, find.byTooltip('Add an event'));
      await _press(tester, find.text('Gym').hitTestable());
      await _press(tester, find.text('Add to day').hitTestable());
      expect(store.saved!.events, hasLength(1));
    });
  }

  test('tasks from before ticks and reminders are read as they were', () {
    final old = {
      'id': 'a',
      'day': '2026-07-21',
      'title': 'Dentist',
      'start': 600,
      'end': 660,
      'place': '',
      'tint': 'sky',
      'weekly': false,
    };
    final event = DayEvent.fromJson(old);
    expect(event.done, isEmpty);
    expect(event.remind, isNull);
    expect(event.ready, isNull);
    expect(event.toJson(), old);
  });
}
