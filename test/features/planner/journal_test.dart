import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dayleaf/features/photos/data/photo_art.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/data/device_journal_store.dart';
import 'package:dayleaf/features/planner/data/journal.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/planner/data/sample_journal.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';
import 'package:dayleaf/features/planner/logic/sample_weather.dart';
import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/shared/dates.dart';

import '../../support/app.dart';

DayEvent _event(DateTime day, {String id = 'a', bool weekly = false}) =>
    DayEvent(
      id: id,
      day: day,
      title: 'Run',
      start: 60,
      end: 90,
      weekly: weekly,
    );

void main() {
  test('everything comes back the same after saving', () async {
    SharedPreferences.setMockInitialValues({});
    final sample = sampleJournal(testToday);
    final journal = sample.copyWith(
      pieces: {
        ...sample.pieces,
        '2026-07-21': const [
          StrokePiece(
            color: 0xFF112233,
            width: 5,
            points: [Offset(1, 2), Offset(3, 4)],
          ),
        ],
      },
      style: const LeafStyle(color: LeafColor.night, paper: LeafPaper.dotted)
          .withPart(
            LeafPart.month,
            const PartStyle(Offset(30, 40), variant: 2, visible: false),
          ),
    );
    await DeviceJournalStore().save(journal);
    final loaded = await DeviceJournalStore().load();
    expect(jsonEncode(loaded!.toJson()), jsonEncode(journal.toJson()));
  });

  test('damaged data opens an empty journal and keeps a copy', () async {
    SharedPreferences.setMockInitialValues({'journal': '{"events": 4'});
    expect((await DeviceJournalStore().load())!.events, isEmpty);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('journal_damaged'), '{"events": 4');
  });

  test('a journal from before photos still opens', () {
    final old = const Journal().toJson()..remove('art');
    expect(Journal.fromJson(old).art, isEmpty);
  });

  test('a journal from when there was one calendar opens in it', () {
    final old = const Journal(
      style: LeafStyle(color: LeafColor.moss, paper: LeafPaper.dotted),
    ).toJson();
    (old['style'] as Map<String, dynamic>)
      ..remove('look')
      ..remove('others');
    final style = Journal.fromJson(old).style;
    expect(style.look, Look.garden);
    expect((style.color, style.paper), (LeafColor.moss, LeafPaper.dotted));
  });

  test('every calendar keeps its own paper, also after saving', () {
    const garden = LeafStyle(color: LeafColor.moss, paper: LeafPaper.dotted);
    final dracula = garden
        .inLook(Look.dracula)
        .copyWith(color: LeafColor.night);
    final saved = Journal.fromJson(
      jsonDecode(jsonEncode(Journal(style: dracula).toJson()))
          as Map<String, dynamic>,
    ).style;
    expect((saved.look, saved.color), (Look.dracula, LeafColor.night));
    final back = saved.inLook(Look.garden);
    expect((back.color, back.paper), (LeafColor.moss, LeafPaper.dotted));
    expect(back.inLook(Look.dracula).color, LeafColor.night);
    expect(back.inLook(Look.workshop).color, LeafColor.rice);
  });

  test('a photo stays while a page shows it, and is swept after', () async {
    const art = PhotoArt(id: 'one', kind: PhotoArtKind.sticker);
    final desk = FakePhotoDesk()
      ..files['one'] = Uint8List(1)
      ..files['left over'] = Uint8List(1);
    final store = MemoryStore(
      Journal(
        pieces: {
          '2026-07-21': [
            StickerPiece(
              sticker: art.name,
              place: const Placement(Offset(9, 9)),
            ),
          ],
        },
        art: const [art],
      ),
    );
    final model = JournalModel(store, desk);
    // The file is no picture, which must not stop the journal from opening.
    await model.load(testToday);
    await pumpEventQueue();
    expect(desk.files.keys, ['one']);

    await model.removeArt(art);
    expect(model.artOf(PhotoArtKind.sticker), isEmpty);
    await JournalModel(store, desk).load(testToday);
    await pumpEventQueue();
    expect(desk.files.keys, ['one']);
  });

  test('a damaged journal does not cost the user their photos', () async {
    final desk = FakePhotoDesk()..files['one'] = Uint8List(1);
    await JournalModel(MemoryStore(const Journal()), desk).load(testToday);
    await pumpEventQueue();
    expect(desk.files, hasLength(1));
  });

  test('a weekly event repeats from its first day on', () {
    final event = _event(testToday, weekly: true);
    expect(event.isOn(testToday), isTrue);
    expect(event.isOn(addDays(testToday, 7)), isTrue);
    expect(event.isOn(addDays(testToday, 140)), isTrue);
    expect(event.isOn(addDays(testToday, 6)), isFalse);
    expect(event.isOn(addDays(testToday, -7)), isFalse);
  });

  test('the model replaces, removes and reports a failed save', () async {
    final store = MemoryStore(const Journal());
    final model = JournalModel(store, FakePhotoDesk());
    await model.load(testToday);
    await model.putEvent(_event(testToday));
    await model.putEvent(_event(addDays(testToday, 1)));
    expect(model.eventsOn(testToday), isEmpty);
    expect(model.eventsOn(addDays(testToday, 1)), hasLength(1));

    store.fails = true;
    await model.removeEvent('a');
    expect(model.saveFailed, isTrue);
    expect(store.saved!.events, hasLength(1));

    store.fails = false;
    await model.setPieces(testToday, const []);
    expect(model.saveFailed, isFalse);
    expect(store.saved!.events, isEmpty);
  });

  test('dates follow the calendar', () {
    expect(weekNumber(DateTime(2026, 7, 21)), 30);
    expect(weekNumber(DateTime(2027, 1, 1)), 53);
    expect(weekNumber(DateTime(2024, 12, 30)), 1);
    // Across the start of summer time in many countries.
    expect(daysBetween(DateTime(2026, 3, 1), DateTime(2026, 5, 1)), 61);
    expect(daysInMonth(2028, 2), 29);
  });

  test('sunrise and sunset are near the real times in Cairo', () {
    void near(DateTime day, int sunrise, int sunset) {
      final weather = sampleWeather(day);
      expect(weather.sunrise, closeTo(sunrise, 6));
      expect(weather.sunset, closeTo(sunset, 6));
    }

    near(DateTime(2026, 6, 21), 5 * 60 + 54, 19 * 60 + 59);
    near(DateTime(2026, 12, 21), 6 * 60 + 47, 16 * 60 + 59);
    expect(sampleWeather(testToday), sampleWeather(testToday));
  });
}
