import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/logic/event_words.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';
import 'package:dayleaf/features/reminders/data/reminder_desk.dart';
import 'package:dayleaf/features/reminders/logic/reminder_plan.dart';
import 'package:dayleaf/l10n/words.dart';
import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/shared/dates.dart';

/// Why no reminder comes: the user does not allow them, or the phone did not
/// take them.
enum ReminderTrouble { off, failed }

/// Keeps what the phone has planned the same as the journal, and brings back
/// what was ticked off on a notification.
class ReminderKeeper {
  ReminderKeeper(this._model, this._desk, this._now, {this.pictureOf});

  final JournalModel _model;
  final ReminderDesk _desk;
  final DateTime Function() _now;

  /// Makes the picture of a notification, for the strip of its task.
  final Future<String?> Function(Look look, EventTint tint)? pictureOf;

  /// The day of a notification that was tapped.
  final opened = ValueNotifier<DateTime?>(null);

  bool get isSupported => _desk.isSupported;

  /// Has the phone ask the user, the first time. Until they allow it, the phone
  /// turns every plan away, so all is planned again after that.
  Future<ReminderTrouble?> ask() async {
    final allowed = await _safely<bool?>(_desk.allow, null);
    if (allowed == false) return ReminderTrouble.off;
    _planned = null;
    _planIfChanged();
    await _working;
    return allowed == null || _failed ? ReminderTrouble.failed : null;
  }

  bool _failed = false;
  Object? _planned;
  Future<void> _working = Future.value();

  /// From when the journal was read.
  Future<void> start() async {
    if (!isSupported) return;
    _desk.listen(() => unawaited(_takeNews()));
    _model.addListener(_planIfChanged);
    await refresh();
  }

  /// Also when the app comes back: time went on and buttons may have been used.
  Future<void> refresh() async {
    if (!isSupported) return;
    await _takeNews();
    _planned = null;
    _planIfChanged();
  }

  Future<void> _takeNews() async {
    for (final (id, day) in await _safely(_desk.takeDone, const <TaskKey>[])) {
      await _model.tick(id, DateTime.parse(day), isDone: true);
    }
    final tapped = await _safely(_desk.takeOpened, null);
    if (tapped != null) opened.value = dayOf(DateTime.parse(tapped.$2));
  }

  void _planIfChanged() {
    // Nothing is planned from samples that were not kept.
    if (_model.isNew) return;
    final now = (_model.events, _model.language, _model.style.look);
    if (now == _planned) return;
    final before = _planned;
    _planned = now;
    final done = before is (List<DayEvent>, Object, Object)
        ? _doneSince(before.$1)
        : const <TaskKey>[];
    // One after the other, so an older plan cannot finish last.
    _working = _working.then((_) async {
      await _safely(() => _desk.forget(done), null);
      _failed = !await _safely(() => _plan().then((_) => true), false);
    });
  }

  List<TaskKey> _doneSince(List<DayEvent> before) {
    final was = {for (final event in before) event.id: event.done};
    return [
      for (final event in _model.events)
        for (final day in event.done.difference(was[event.id] ?? const {}))
          (event.id, day),
      for (final id in was.keys.toSet().difference({
        for (final event in _model.events) event.id,
      }))
        (id, dayKey(_now())),
    ];
  }

  Future<void> _plan() async {
    final words = lookupWords(_model.language.locale);
    await _desk.plan(
      [
        for (final (:event, :day, :at) in nextReminders(_model.events, _now()))
          Reminder(
            key: (event.id, dayKey(day)),
            at: at,
            title: event.nameIn(words),
            body: [
              words.remindBody(RemindTime.of(event.remind)?.name ?? 'now'),
              if (event.place.isNotEmpty) event.place,
            ].join('\n'),
            picture: await pictureOf?.call(_model.style.look, event.tint),
          ),
      ],
      (done: words.remindDone, later: words.remindLater),
    );
  }

  /// A calendar works without reminders, so trouble with them stays here.
  Future<T> _safely<T>(Future<T> Function() ask, T otherwise) async {
    try {
      return await ask();
    } catch (error) {
      debugPrint('Reminders: $error');
      return otherwise;
    }
  }

  void dispose() {
    _model.removeListener(_planIfChanged);
    opened.dispose();
  }
}
