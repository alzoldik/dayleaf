import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:dayleaf/features/photos/data/photo_art.dart';
import 'package:dayleaf/features/photos/data/photo_desk.dart';
import 'package:dayleaf/features/photos/logic/photo_shelf.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/data/journal.dart';
import 'package:dayleaf/features/planner/data/journal_store.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/planner/data/sample_journal.dart';
import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/shared/dates.dart';
import 'package:dayleaf/shared/language.dart';

/// Holds the journal while the app is open and saves every change.
class JournalModel extends ChangeNotifier {
  JournalModel(this._store, this.photos);

  final JournalStore _store;
  final PhotoDesk photos;
  Journal _journal = const Journal();
  Future<void> _saving = Future.value();
  bool _saveFailed = false;
  bool _isNew = false;
  Language _language = Language.english;
  DateTime _today = DateTime(0);

  /// What the user chose, or null to follow the phone.
  final chosenLanguage = ValueNotifier<Language?>(null);

  /// The calendar on the screen. It comes with the style of the pages.
  final look = ValueNotifier(Look.garden);

  LeafStyle get style => _journal.style;

  /// Changes only when the look of some page does.
  Object get leafVersion => (_journal.style, _journal.pieces);

  bool get introSeen => _journal.introSeen;

  /// True the first time, when nothing was saved before.
  bool get isNew => _isNew;

  /// True when the last change could not be written to the device.
  bool get saveFailed => _saveFailed;

  @override
  void dispose() {
    chosenLanguage.dispose();
    look.dispose();
    super.dispose();
  }

  Language get language => _language;

  /// The language on the screen. Set while the app is being built, so nobody is
  /// told: everything is built anew anyway.
  set language(Language language) {
    if (language == _language) return;
    _language = language;
    _journal = _isNew ? _sample() : _spoken(_journal);
  }

  Future<void> chooseLanguage(Language language) async {
    chosenLanguage.value = language;
    // Nothing is saved before the introduction is over.
    if (!_isNew) await _change(_journal.copyWith(language: language));
  }

  Journal _spoken(Journal journal) =>
      journal.copyWith(style: journal.style.inLanguage(_language));

  Journal _sample() => _spoken(sampleJournal(_today, _language));

  Future<void> load(DateTime today) async {
    final saved = await _store.load();
    _today = today;
    _isNew = saved == null;
    _journal = saved == null ? _sample() : _spoken(saved);
    chosenLanguage.value = saved?.language;
    look.value = style.look;
    final used = _usedPhotos();
    if (used.isNotEmpty) {
      await photoShelf.fill(used, photos.read);
      // Pictures that left the list stay until no page shows them.
      unawaited(photos.sweep(used).catchError((_) {}));
    }
    notifyListeners();
  }

  List<DayEvent> get events => _journal.events;

  /// What the user plans most often, the latest of each to start the next from.
  List<DayEvent> get favourites {
    final kinds = <Object, List<DayEvent>>{};
    for (final event in _journal.events) {
      if (event.id.startsWith(sampleId)) continue;
      (kinds[event.ready ?? event.title.toLowerCase()] ??= []).add(event);
    }
    final often = kinds.values.toList().reversed.toList();
    mergeSort(often, compare: (a, b) => b.length - a.length);
    return [for (final kind in often.take(6)) kind.last];
  }

  List<DayEvent> eventsOn(DateTime day) =>
      _journal.events.where((event) => event.isOn(day)).toList()
        ..sort((a, b) => a.start.compareTo(b.start));

  List<LeafPiece> piecesOn(DateTime day) =>
      _journal.pieces[dayKey(day)] ?? const [];

  /// Adds the event, or replaces the one with the same id.
  Future<void> putEvent(DayEvent event) => _change(
    _journal.copyWith(
      events: [
        for (final other in _journal.events)
          if (other.id != event.id) other,
        event,
      ],
    ),
  );

  /// Ticks the event off for one day, or takes the tick away.
  Future<void> tick(String id, DateTime day, {required bool isDone}) => _change(
    _journal.copyWith(
      events: [
        for (final event in _journal.events)
          event.id == id ? event.ticked(day, isDone: isDone) : event,
      ],
    ),
  );

  /// Whether something was planned on the day and all of it is done.
  bool isFinished(DateTime day) {
    var any = false;
    for (final event in _journal.events) {
      if (!event.isOn(day)) continue;
      if (!event.isDoneOn(day)) return false;
      any = true;
    }
    return any;
  }

  Future<void> removeEvent(String id) => _change(
    _journal.copyWith(
      events: [
        for (final event in _journal.events)
          if (event.id != id) event,
      ],
    ),
  );

  Future<void> setPieces(DateTime day, List<LeafPiece> pieces) {
    final all = {..._journal.pieces}..remove(dayKey(day));
    if (pieces.isNotEmpty) all[dayKey(day)] = pieces;
    return _change(_journal.copyWith(pieces: all));
  }

  List<PhotoArt> artOf(PhotoArtKind kind) => [
    for (final art in _journal.art)
      if (art.kind == kind) art,
  ];

  Future<void> addArt(PhotoArt art) =>
      _change(_journal.copyWith(art: [art, ..._journal.art]));

  /// Takes it out of the list. Pages that show it keep it.
  Future<void> removeArt(PhotoArt art) => _change(
    _journal.copyWith(
      art: [
        for (final other in _journal.art)
          if (other.id != art.id) other,
      ],
    ),
  );

  Set<String> _usedPhotos() => {
    for (final art in _journal.art) art.id,
    for (final piece in _journal.pieces.values.expand((page) => page))
      ?switch (piece) {
        StickerPiece(:final sticker) => PhotoArt.idIn(sticker),
        TapePiece(:final washi) => PhotoArt.idIn(washi),
        _ => null,
      },
  };

  Future<void> setStyle(LeafStyle style) =>
      _change(_journal.copyWith(style: style.inLanguage(_language)));

  /// Keeps what was chosen in the introduction. [pieces] go on [day].
  Future<void> finishIntro(
    DateTime day,
    LeafStyle style, [
    List<LeafPiece> pieces = const [],
  ]) {
    _isNew = false;
    return _change(
      _journal.copyWith(
        introSeen: true,
        language: chosenLanguage.value,
        style: style.inLanguage(_language),
        pieces: pieces.isEmpty
            ? null
            : {
                ..._journal.pieces,
                dayKey(day): [...piecesOn(day), ...pieces],
              },
      ),
    );
  }

  Future<void> _change(Journal journal) {
    _journal = journal;
    look.value = style.look;
    notifyListeners();
    // One after the other, so an older save cannot finish last.
    return _saving = _saving.then((_) async {
      var failed = false;
      try {
        await _store.save(journal);
      } catch (_) {
        failed = true;
      }
      if (failed != _saveFailed) {
        _saveFailed = failed;
        notifyListeners();
      }
    });
  }
}
