import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/home/logic/time_steps.dart';
import 'package:dayleaf/features/home/presentation/widgets/event_card.dart';
import 'package:dayleaf/features/home/presentation/widgets/flip_time.dart';
import 'package:dayleaf/features/home/presentation/widgets/ready_list.dart';
import 'package:dayleaf/features/home/presentation/widgets/remind_row.dart';
import 'package:dayleaf/features/home/presentation/widgets/ring_note.dart';
import 'package:dayleaf/features/home/presentation/widgets/tint_tapes.dart';
import 'package:dayleaf/features/home/presentation/widgets/weekly_stamp.dart';
import 'package:dayleaf/features/leaf/art/washi.dart';
import 'package:dayleaf/features/leaf/presentation/paper_note.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/data/ready_task.dart';
import 'package:dayleaf/features/planner/logic/event_words.dart';
import 'package:dayleaf/features/reminders/logic/reminder_plan.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/date_words.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/round_button.dart';

/// What to do after the sheet closes. Null means nothing changed.
sealed class EventEdit {}

class PutEvent extends EventEdit {
  PutEvent(this.event);

  final DayEvent event;
}

class RemoveEvent extends EventEdit {
  RemoveEvent(this.id);

  final String id;
}

Future<EventEdit?> showEventSheet(
  BuildContext context, {
  required DateTime day,
  required DateTime now,
  DayEvent? event,
  List<DayEvent> favourites = const [],
  bool canRemind = false,
}) => showModalBottomSheet<EventEdit>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  barrierColor: context.colors.barrier,
  elevation: 0,
  constraints: const BoxConstraints(maxWidth: 520),
  builder: (_) => OnNote(
    builder: (context) => _EventSheet(
      day: day,
      now: now,
      event: event,
      name: event?.nameIn(context.words),
      favourites: favourites,
      canRemind: canRemind,
    ),
  ),
);

class _EventSheet extends StatefulWidget {
  const _EventSheet({
    required this.day,
    required this.now,
    required this.event,
    required this.name,
    required this.favourites,
    required this.canRemind,
  });

  final DateTime day;
  final DateTime now;
  final DayEvent? event;

  /// The name of the event in the language of the app.
  final String? name;

  /// What the user plans most often.
  final List<DayEvent> favourites;
  final bool canRemind;

  @override
  State<_EventSheet> createState() => _EventSheetState();
}

class _EventSheetState extends State<_EventSheet> {
  late final _title = TextEditingController(text: widget.name);
  late final _place = TextEditingController(text: widget.event?.place);
  late int _start = widget.event?.start ?? firstStart(widget.day, widget.now);
  late int _end = widget.event?.end ?? min(_start + 60, lastMinute);
  late EventTint _tint = widget.event?.tint ?? EventTint.leaf;
  late bool _weekly = widget.event?.weekly ?? false;
  late int? _remind = widget.event == null
      ? (widget.canRemind ? RemindTime.now.minutes : null)
      : widget.event!.remind;

  /// The suggestion that was taken, for as long as its name stays.
  late ReadyTask? _ready = widget.event?.ready;

  /// The name of what was taken from the list.
  String _picked = '';

  @override
  void initState() {
    super.initState();
    // Each line takes the lettering of what is written on it.
    for (final line in [_title, _place]) {
      line.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    super.dispose();
  }

  void _pick(
    String name,
    EventTint tint,
    int minutes, {
    ReadyTask? ready,
    String place = '',
  }) {
    HapticFeedback.selectionClick();
    setState(() {
      _picked = name;
      _ready = ready;
      _title.text = name;
      _place.text = place;
      _tint = tint;
      _end = (_start + minutes).clamp(_start, lastMinute);
    });
  }

  void _setStart(int minutes) => setState(() {
    final length = _end - _start;
    _start = minutes;
    _end = (minutes + length).clamp(minutes, lastMinute);
  });

  // An event cannot end before it starts.
  void _setEnd(int minutes) =>
      setState(() => _end = minutes < _start ? _start : minutes);

  DayEvent get _event {
    final title = _title.text.trim();
    // Another name makes it the user's own.
    final ready = _ready?.name;
    final isReady = ready != null && context.words.readyTask(ready) == title;
    return DayEvent(
      id: widget.event?.id ?? 'event-${DateTime.now().microsecondsSinceEpoch}',
      day: widget.event?.day ?? widget.day,
      title: title,
      start: _start,
      end: _end,
      place: _place.text.trim(),
      tint: _tint,
      weekly: _weekly,
      ready: isReady ? _ready : null,
      remind: _remind,
      done: widget.event?.done ?? const {},
    );
  }

  void _save() => Navigator.pop(context, PutEvent(_event));

  Future<void> _delete(DayEvent event) async {
    final words = context.words;
    final delete = await askOnPaper(
      context,
      icon: CuteIcon.trash,
      title: words.deleteEventTitle(event.nameIn(words)),
      body: event.weekly ? words.deleteEveryWeek : words.deleteOnce,
      yes: words.delete,
      no: words.keepIt,
    );
    if (delete && mounted) Navigator.pop(context, RemoveEvent(event.id));
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final words = context.words;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return RingNote(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 46,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            context.language.longDay(widget.day),
                            style: context.title(28),
                          ),
                        ),
                        if (event != null)
                          RoundButton(
                            icon: CuteIcon.trash,
                            label: words.delete,
                            onPressed: () => _delete(event),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _preview(),
                  const SizedBox(height: 14),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeInOut,
                    alignment: Alignment.topCenter,
                    child: _offersTasks
                        ? Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: ReadyList(
                              own: widget.favourites,
                              picked: _picked,
                              onOwn: (own) => _pick(
                                own.nameIn(words),
                                own.tint,
                                own.end - own.start,
                                ready: own.ready,
                                place: own.place,
                              ),
                              onReady: (task) => _pick(
                                words.readyTask(task.name),
                                task.tint,
                                task.minutes,
                                ready: task,
                              ),
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                  _line(_title, hint: words.planHint, size: 27, next: true),
                  _line(_place, hint: words.placeHint, size: 20),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: FlipTime(
                          label: words.from,
                          minutes: _start,
                          onChanged: _setStart,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FlipTime(
                          label: words.to,
                          minutes: _end,
                          onChanged: _setEnd,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TintTapes(
                    tint: _tint,
                    onChanged: (tint) => setState(() => _tint = tint),
                  ),
                  if (widget.canRemind) ...[
                    const SizedBox(height: 4),
                    RemindRow(
                      minutes: _remind,
                      onChanged: (minutes) => setState(() => _remind = minutes),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // Always in reach, on small phones and above the keyboard too.
          Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              12,
              22,
              18 +
                  (keyboard > 0
                      ? keyboard
                      : MediaQuery.viewPaddingOf(context).bottom),
            ),
            child: Row(
              children: [
                WeeklyStamp(
                  isOn: _weekly,
                  onChanged: (value) => setState(() => _weekly = value),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton(
                    onPressed: _title.text.trim().isEmpty ? null : _save,
                    child: Text(event == null ? words.addToDay : words.save),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Suggestions are for a new task and until the user writes one: the keyboard
  /// needs their room.
  bool get _offersTasks {
    final title = _title.text.trim();
    return widget.event == null &&
        MediaQuery.viewInsetsOf(context).bottom == 0 &&
        (title.isEmpty || title == _picked);
  }

  /// The event as it will show on the day, taped to the note.
  Widget _preview() {
    final event = _event;
    return ExcludeSemantics(
      child: IgnorePointer(
        child: Transform.rotate(
          angle: -.012,
          child: SizedBox(
            height: MediaQuery.textScalerOf(context).scale(54),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: EventCard(
                    event: event.title.isEmpty
                        ? event.titled(context.words.somethingNice)
                        : event,
                    onTap: () {},
                  ),
                ),
                PositionedDirectional(
                  top: 0,
                  end: 46,
                  child: CustomPaint(
                    painter: _TapePainter(context.kit.note.smallTape),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// A line of the notebook to write on by hand.
  Widget _line(
    TextEditingController text, {
    required String hint,
    required double size,
    bool next = false,
  }) {
    final language = context.language;
    final written = Language.ofText(text.text) ?? language;
    final note = context.kit.note;
    TextStyle hand(Language language, Color color) =>
        context.letters.hand.style(
          language,
          size,
          height: language.isArabic ? 1.4 : 1.15,
          color: color,
        );
    final rule = UnderlineInputBorder(
      borderSide: BorderSide(color: note.writingLine, width: 1.3),
    );
    return TextField(
      controller: text,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: next ? TextInputAction.next : TextInputAction.done,
      textDirection: written.direction,
      style: hand(written, context.colors.ink),
      cursorColor: context.colors.accent,
      decoration: InputDecoration(
        isDense: true,
        filled: false,
        hintText: hint,
        hintTextDirection: language.direction,
        hintStyle: hand(language, note.hint),
        contentPadding: const EdgeInsets.fromLTRB(2, 9, 2, 7),
        border: rule,
        enabledBorder: rule,
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: context.colors.cloth, width: 2),
        ),
      ),
    );
  }
}

class _TapePainter extends CustomPainter {
  const _TapePainter(this.tape);

  final Washi tape;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(0, 1)
      ..scale(.72)
      ..rotate(.09);
    paintTape(canvas, tape, 74);
  }

  @override
  bool shouldRepaint(_TapePainter old) => old.tape != tape;
}
