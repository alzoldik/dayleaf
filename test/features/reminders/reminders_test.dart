import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/data/journal.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';
import 'package:dayleaf/features/reminders/logic/reminder_keeper.dart';
import 'package:dayleaf/features/reminders/logic/reminder_plan.dart';
import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/shared/language.dart';

import '../../support/app.dart';

DayEvent _event(
  String id, {
  DateTime? day,
  int start = 600,
  int? remind = 0,
  bool weekly = false,
  Set<String> done = const {},
}) => DayEvent(
  id: id,
  day: day ?? testToday,
  title: id,
  start: start,
  end: start + 30,
  remind: remind,
  weekly: weekly,
  done: done,
);

Future<void> _press(WidgetTester tester, Finder what) async {
  await tester.tap(what);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadFonts);

  group('what is planned', () {
    final now = testToday.add(const Duration(hours: 10, minutes: 30));

    test('comes before the task, in order, and never in the past', () {
      final next = nextReminders([
        _event('late', start: 20 * 60),
        _event('gone', start: 10 * 60),
        _event('just gone', start: 11 * 60, remind: 60),
        _event('soon', start: 11 * 60, remind: 10),
        _event('quiet', start: 12 * 60, remind: null),
        _event('done', start: 13 * 60, done: {'2026-07-21'}),
      ], now);
      expect([for (final one in next) one.event.id], ['soon', 'late']);
      expect(next.first.at, DateTime(2026, 7, 21, 10, 50));
    });

    test('can be on the evening before', () {
      final next = nextReminders([
        _event('early', day: DateTime(2026, 7, 23), start: 20, remind: 60),
      ], now);
      expect(next.single.at, DateTime(2026, 7, 22, 23, 20));
      expect(next.single.day, DateTime(2026, 7, 23));
    });

    test('skips the week a weekly task is done', () {
      final next = nextReminders([
        _event(
          'gym',
          day: DateTime(2026, 6, 2),
          start: 12 * 60,
          weekly: true,
          done: {'2026-07-21'},
        ),
      ], now);
      expect(next.first.at, DateTime(2026, 7, 28, 12));
      expect(next[1].at, DateTime(2026, 8, 4, 12));
      expect(next, hasLength(reminderLimit));
    });

    test('keeps the nearest ones when there are too many', () {
      final next = nextReminders([
        for (var i = 0; i < 7; i++)
          _event('w$i', day: DateTime(2026, 7, 20 + i), weekly: true),
      ], now);
      expect(next, hasLength(reminderLimit));
      final days = next.last.at.difference(now).inDays;
      expect(days, lessThan(60));
      for (var i = 1; i < next.length; i++) {
        expect(next[i].at.isBefore(next[i - 1].at), isFalse);
      }
    });
  });

  testWidgets('the phone asks when the first task is saved', (tester) async {
    final desk = FakeReminderDesk(isFresh: true);
    await openApp(tester, store: MemoryStore(const Journal()), reminders: desk);
    expect(desk.asked, 0);
    await _press(tester, find.byTooltip('Add an event'));
    await _press(tester, find.text('Gym'));
    await _press(tester, find.text('10 min before'));
    await _press(tester, find.text('Add to day'));
    expect(desk.asked, 1);
    expect(desk.planned, isEmpty);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    final reminder = desk.planned.single;
    expect(reminder.title, 'Gym');
    expect(reminder.at, DateTime(2026, 7, 21, 8, 50));
    expect(reminder.body, startsWith('In 10 minutes'));
    expect(find.textContaining('turned off'), findsNothing);
  });

  testWidgets('a task without a reminder asks for nothing', (tester) async {
    final desk = FakeReminderDesk();
    await openApp(tester, store: MemoryStore(const Journal()), reminders: desk);
    await _press(tester, find.byTooltip('Add an event'));
    await _press(tester, find.text('Gym'));
    await _press(tester, find.text('None'));
    await _press(tester, find.text('Add to day'));
    expect(desk.asked, 0);
    expect(desk.planned, isEmpty);
  });

  testWidgets('it says once when the phone may not remind', (tester) async {
    final desk = FakeReminderDesk(allowed: false);
    await openApp(tester, store: MemoryStore(const Journal()), reminders: desk);
    await _press(tester, find.byTooltip('Add an event'));
    await _press(tester, find.text('Gym'));
    await _press(tester, find.text('Add to day'));
    expect(find.textContaining('turned off'), findsOneWidget);
    // The task itself is there all the same.
    expect(find.text('Gym'), findsOneWidget);
  });

  testWidgets('it says so when the phone takes no reminder', (tester) async {
    final desk = FakeReminderDesk()..fails = true;
    final store = await openApp(
      tester,
      store: MemoryStore(const Journal()),
      reminders: desk,
    );
    await _press(tester, find.byTooltip('Add an event'));
    await _press(tester, find.text('Gym'));
    await _press(tester, find.text('Add to day'));
    expect(find.textContaining('did not take'), findsOneWidget);
    expect(store.saved!.events, hasLength(1));
  });

  testWidgets('it says so when the time has passed', (tester) async {
    final desk = FakeReminderDesk();
    await openApp(
      tester,
      store: MemoryStore(const Journal()),
      reminders: desk,
      now: testToday.add(const Duration(hours: 15)),
    );
    await _press(tester, find.byTooltip('Add an event'));
    await _press(tester, find.text('Gym'));
    // It starts in the next hour, not on a morning that is over.
    await _press(tester, find.text('AM').first);
    await _press(tester, find.text('Add to day'));
    expect(desk.planned, isEmpty);
    expect(find.textContaining('no reminder will come'), findsOneWidget);
  });

  testWidgets('it says when a weekly one starts next week', (tester) async {
    final semantics = tester.ensureSemantics();
    final desk = FakeReminderDesk();
    await openApp(
      tester,
      store: MemoryStore(const Journal()),
      reminders: desk,
      now: testToday.add(const Duration(hours: 15)),
    );
    await _press(tester, find.byTooltip('Add an event'));
    await _press(tester, find.text('Gym'));
    await _press(tester, find.text('AM').first);
    await _press(tester, find.bySemanticsLabel('Every week'));
    await _press(tester, find.text('Add to day'));
    expect(desk.planned.first.at, DateTime(2026, 7, 28, 4));
    expect(find.textContaining('comes next week'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a task of this afternoon rings today', (tester) async {
    final desk = FakeReminderDesk();
    await openApp(
      tester,
      store: MemoryStore(const Journal()),
      reminders: desk,
      now: testToday.add(const Duration(hours: 15, minutes: 7)),
    );
    await _press(tester, find.byTooltip('Add an event'));
    await _press(tester, find.text('Gym'));
    await _press(tester, find.text('Add to day'));
    expect(desk.planned.single.at, DateTime(2026, 7, 21, 16));
    expect(find.textContaining('has passed'), findsNothing);
  });

  testWidgets('done on a notification is done in the app', (tester) async {
    final desk = FakeReminderDesk();
    final store = await openApp(
      tester,
      store: MemoryStore(Journal(events: [_event('Gym')])),
      reminders: desk,
    );
    expect(desk.planned, hasLength(1));
    desk
      ..done = [('Gym', '2026-07-21')]
      ..tell();
    await tester.pumpAndSettle();
    expect(store.saved!.events.single.done, {'2026-07-21'});
    expect(desk.planned, isEmpty);
    expect(desk.forgotten, contains(('Gym', '2026-07-21')));
  });

  testWidgets('a tapped notification opens its day', (tester) async {
    final desk = FakeReminderDesk()..opened = ('Gym', '2026-07-24');
    await openApp(
      tester,
      store: MemoryStore(
        Journal(events: [_event('Gym', day: DateTime(2026, 7, 24))]),
      ),
      reminders: desk,
    );
    expect(find.text('Gym'), findsOneWidget);
    expect(find.text('Back to today'), findsOneWidget);
  });

  testWidgets('it speaks the language of the app', (tester) async {
    final desk = FakeReminderDesk();
    await openApp(
      tester,
      phone: Language.arabic,
      store: MemoryStore(Journal(events: [_event('جيم')])),
      reminders: desk,
    );
    expect(desk.planned.single.body, contains('هيا بنا'));
  });

  test('a notification looks like the calendar it comes from', () async {
    final desk = FakeReminderDesk();
    final model = JournalModel(
      MemoryStore(Journal(events: [_event('gym')])),
      FakePhotoDesk(),
    );
    await model.load(testToday);
    final keeper = ReminderKeeper(
      model,
      desk,
      () => testToday,
      pictureOf: (look, tint) async => '${look.name} ${tint.name}',
    );
    addTearDown(keeper.dispose);
    await keeper.start();
    await pumpEventQueue();
    expect(desk.planned.single.picture, 'garden leaf');
    await model.setStyle(model.style.inLook(Look.dracula));
    await pumpEventQueue();
    expect(desk.planned.single.picture, 'dracula leaf');
  });

  testWidgets('samples never ring', (tester) async {
    final desk = FakeReminderDesk();
    await openApp(tester, reminders: desk);
    expect(desk.planned, isEmpty);
  });

  testWidgets('nothing is offered where it would not come', (tester) async {
    final desk = FakeReminderDesk(isSupported: false);
    final store = await openApp(
      tester,
      store: MemoryStore(const Journal()),
      reminders: desk,
    );
    await _press(tester, find.byTooltip('Add an event'));
    expect(find.text('10 min before'), findsNothing);
    await _press(tester, find.text('Gym'));
    await _press(tester, find.text('Add to day'));
    expect(store.saved!.events.single.remind, isNull);
    expect(desk.asked, 0);
  });
}
