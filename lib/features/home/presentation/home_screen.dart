import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/customize/presentation/customize_screen.dart';
import 'package:dayleaf/features/decorate/presentation/decorate_screen.dart';
import 'package:dayleaf/features/home/logic/leaf_travel.dart';
import 'package:dayleaf/features/home/logic/pad_layout.dart';
import 'package:dayleaf/features/home/presentation/day_view.dart';
import 'package:dayleaf/features/home/presentation/month_view.dart';
import 'package:dayleaf/features/home/presentation/week_view.dart';
import 'package:dayleaf/features/home/presentation/widgets/event_sheet.dart';
import 'package:dayleaf/features/home/presentation/widgets/leaf_sky.dart';
import 'package:dayleaf/features/home/presentation/widgets/pad_opening.dart';
import 'package:dayleaf/features/home/presentation/widgets/view_switch.dart';
import 'package:dayleaf/features/intro/presentation/intro.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/leaf/presentation/leaf_thumbs.dart';
import 'package:dayleaf/features/leaf/presentation/paper_note.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';
import 'package:dayleaf/features/reminders/logic/reminder_keeper.dart';
import 'package:dayleaf/features/reminders/logic/reminder_plan.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/date_words.dart';
import 'package:dayleaf/shared/dates.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/round_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.model,
    required this.reminders,
    required this.now,
  });

  final JournalModel model;
  final ReminderKeeper reminders;
  final DateTime Function() now;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// The way from an empty screen to the calendar.
enum _Stage { loading, intro, opening, ready }

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final _model = widget.model..addListener(_warnIfNotSaved);
  late final _opening = AnimationController(
    vsync: this,
    duration: PadOpening.duration,
  )..addListener(_followOpening);

  /// Brings in everything around the pad.
  late final _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );
  final _thumbs = LeafThumbs();
  late final _sky = LeafSky(vsync: this, model: _model, thumbs: _thumbs);

  /// Draws the line around the day, once its page lies still.
  late final _ring = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final _places = {
    for (final view in [CalendarView.week, CalendarView.month])
      view: LeafPlaces(inAir: _sky.inAir, ring: _ring),
  };
  late DateTime _today = dayOf(widget.now());
  late DateTime _day = _today;

  /// Where the list of weeks or months opens.
  late DateTime _start = _today;

  /// What the title says while a list of weeks or months scrolls.
  late DateTime _shownMonth = _today;
  CalendarView _view = CalendarView.day;

  /// The page on the pad, and the part of the screen that lists can be seen in.
  Rect _leaf = Rect.zero;
  Rect _window = Rect.zero;
  _Stage _stage = _Stage.loading;
  bool _warned = false;

  /// False while pages are on their way to another view.
  bool _settled = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.reminders.opened.addListener(_showReminded);
    unawaited(_load());
  }

  Future<void> _load() async {
    await _model.load(_today);
    if (!mounted) return;
    unawaited(widget.reminders.start());
    if (!_model.introSeen) {
      setState(() => _stage = _Stage.intro);
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _ready();
    } else {
      setState(() => _stage = _Stage.opening);
      unawaited(_playOpening());
    }
  }

  Future<void> _playOpening() async {
    // The first frame is the slowest one, so the clock starts after it.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || _stage != _Stage.opening) return;
    unawaited(_opening.forward(from: 0));
  }

  /// The rest comes in while the last page is still in the air.
  void _followOpening() {
    if (_stage != _Stage.opening ||
        _opening.value < .74 ||
        _reveal.isAnimating) {
      return;
    }
    _reveal.forward(from: 0).then((_) {
      if (mounted && _stage == _Stage.opening) _ready();
    });
  }

  void _ready() {
    setState(() => _stage = _Stage.ready);
    _opening.value = 1;
    _reveal.value = 1;
  }

  void _showIntro() => setState(() {
    _reveal.value = 0;
    _stage = _Stage.intro;
    _view = CalendarView.day;
    _day = _today;
    _shownMonth = _today;
  });

  Future<void> _leaveIntro(LeafStyle style, List<LeafPiece> pieces) async {
    unawaited(_model.finishIntro(_today, style, pieces));
    MediaQuery.disableAnimationsOf(context)
        ? _reveal.value = 1
        : await _reveal.animateTo(
            1,
            duration: const Duration(milliseconds: 950),
          );
    if (mounted) _ready();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    unawaited(widget.reminders.refresh());
    final today = dayOf(widget.now());
    if (today == _today) return;
    // The app stayed open overnight: a page left on today moves along.
    setState(() {
      if (_day == _today) _day = today;
      _today = today;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.reminders.opened.removeListener(_showReminded);
    _opening.dispose();
    _reveal.dispose();
    _model.removeListener(_warnIfNotSaved);
    _sky.dispose();
    _ring.dispose();
    _thumbs.dispose();
    super.dispose();
  }

  void _warnIfNotSaved() {
    if (_model.saveFailed && !_warned && mounted) {
      tellOnPaper(context, context.words.changeNotSaved);
    }
    _warned = _model.saveFailed;
  }

  /// Goes to another view and takes along the pages that both of them show.
  void _show(CalendarView view) {
    if (view == _view) return;
    final from = _view;
    final seen = _seenDay();
    if (from == CalendarView.day || view == CalendarView.day) {
      final place = from == CalendarView.day ? _leaf : _placeOf(_day);
      _go(view, _day, {_day: place});
    } else {
      final first = weekStartOf(seen, context.language.firstWeekday);
      final week = [for (var i = 0; i < 7; i++) addDays(first, i)];
      _go(view, seen, {
        for (final day in week) day: ?_sky.of(day) ?? _places[from]!.of(day),
      });
    }
  }

  void _open(DateTime day, Rect from) {
    _day = day;
    _go(CalendarView.day, day, {day: from});
  }

  void _go(CalendarView view, DateTime start, Map<DateTime, Rect> from) {
    final still = MediaQuery.disableAnimationsOf(context);
    setState(() {
      _view = view;
      _start = start;
      _shownMonth = start;
      _settled = still;
    });
    _ring.value = still ? 1 : 0;
    if (still) return;
    // Where they go is known once the other view is laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _view == view) unawaited(_fly(view, from));
    });
  }

  Future<void> _fly(CalendarView view, Map<DateTime, Rect> from) async {
    var delay = 0.0;
    final flights = <LeafFlight>[];
    for (final MapEntry(key: day, value: rect) in from.entries) {
      final to = view == CalendarView.day ? _leaf : _places[view]!.of(day);
      if (to == null || !(_window.overlaps(rect) || _window.overlaps(to))) {
        continue;
      }
      flights.add(LeafFlight(day: day, from: rect, to: to, delay: delay));
      delay += .024;
    }
    await _sky.send(flights, MediaQuery.devicePixelRatioOf(context));
    if (!mounted || _view != view) return;
    setState(() => _settled = true);
    if (flights.length == 1) unawaited(HapticFeedback.lightImpact());
    if (view != CalendarView.day) unawaited(_ring.forward(from: 0));
  }

  /// Where the page of the day is in the list, or the side it would come from
  /// when the list was scrolled away from it.
  Rect _placeOf(DateTime day) {
    final flying = _sky.of(day);
    if (flying != null) return flying;
    final place = _places[_view]!.of(day);
    if (place != null && _window.overlaps(place)) return place;
    final isAbove = day.isBefore(_seenDay());
    return Rect.fromCenter(
      center: Offset(
        _window.center.dx,
        isAbove ? _window.top - 80 : _window.bottom + 80,
      ),
      width: 78,
      height: 78 / leafSize.aspectRatio,
    );
  }

  /// The day the user is on, or the first one on the screen without it.
  DateTime _seenDay() {
    final places = _places[_view];
    if (places == null) return _day;
    bool isSeen(DateTime day) {
      final place = places.of(day);
      return place != null && _window.contains(place.center);
    }

    if (isSeen(_day)) return _day;
    final seen = places.days.where(isSeen).toList()..sort();
    return seen.firstOrNull ?? _day;
  }

  void _setDay(DateTime day) => setState(() {
    _day = day;
    _shownMonth = day;
  });

  void _tick(DateTime day, DayEvent event) {
    final isDone = !event.isDoneOn(day);
    unawaited(
      isDone ? HapticFeedback.mediumImpact() : HapticFeedback.selectionClick(),
    );
    unawaited(_model.tick(event.id, day, isDone: isDone));
  }

  Future<void> _editEvent(DateTime day, [DayEvent? event]) async {
    final edit = await showEventSheet(
      context,
      day: day,
      now: widget.now(),
      event: event,
      favourites: _model.favourites,
      canRemind: widget.reminders.isSupported,
    );
    switch (edit) {
      case PutEvent(:final event):
        await _model.putEvent(event);
        if (event.remind != null) await _remind(event);
      case RemoveEvent(:final id):
        await _model.removeEvent(id);
      case null:
        break;
    }
  }

  bool _toldAboutReminders = false;

  /// The phone asks here the first time, when the reason is clear.
  Future<void> _remind(DayEvent event) async {
    final trouble = await widget.reminders.ask();
    if (!mounted) return;
    final words = context.words;
    final now = widget.now();
    switch (trouble) {
      case ReminderTrouble.off when _toldAboutReminders:
        break;
      case ReminderTrouble.off:
        _toldAboutReminders = true;
        tellOnPaper(context, words.remindersOff);
      case ReminderTrouble.failed:
        tellOnPaper(context, words.reminderFailed);
      case null:
        // Nobody waits for one on a day that is over.
        final today = dayOf(now);
        if (!event.isOn(today) || event.isDoneOn(today)) return;
        final next = nextReminders([event], now);
        if (next.isEmpty) {
          tellOnPaper(context, words.reminderPast);
        } else if (next.first.day != today) {
          tellOnPaper(context, words.reminderNextWeek);
        }
    }
  }

  /// Opens the day of a notification that was tapped. A page that is being
  /// decorated stays open above it.
  void _showReminded() {
    final day = widget.reminders.opened.value;
    if (day == null || _stage == _Stage.intro) return;
    widget.reminders.opened.value = null;
    setState(() {
      _view = CalendarView.day;
      _settled = true;
      _day = day;
      _shownMonth = day;
    });
  }

  void _push(Widget screen) => Navigator.of(context).push(
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) => screen,
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
  );

  void _decorate() => _push(DecorateScreen(model: _model, day: _day));
  void _customize() =>
      _push(CustomizeScreen(model: _model, day: _day, onIntro: _showIntro));

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: false,
    body: _stage == _Stage.loading
        ? const SizedBox.expand()
        : ListenableBuilder(
            listenable: _model,
            builder: (context, _) => LayoutBuilder(builder: _build),
          ),
  );

  Widget _build(BuildContext context, BoxConstraints constraints) {
    final safe = MediaQuery.paddingOf(context);
    final top = safe.top + 60;
    final bottom = safe.bottom + ViewSwitch.height + 24;
    final layout = PadLayout(
      constraints.biggest,
      top: top,
      bottom: bottom,
      fromRight: context.language.isArabic,
    );
    _leaf = layout.leaf;
    _window = Rect.fromLTRB(
      0,
      top,
      constraints.maxWidth,
      constraints.maxHeight - bottom,
    );
    final header = Positioned(
      key: const ValueKey('header'),
      top: safe.top + 6,
      left: 16 + safe.left,
      right: 16 + safe.right,
      child: _header(),
    );
    final hasList = _view != CalendarView.day || !_settled;
    final calendar = Stack(
      children: [
        // A torn page flies over the buttons, but lists scroll under them.
        if (!hasList) header,
        Positioned.fill(
          // The buttons change their place in this list, and the views must not
          // be built anew for that.
          key: const ValueKey('views'),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            child: switch (_view) {
              CalendarView.day => DayView(
                key: const ValueKey(CalendarView.day),
                model: _model,
                day: _day,
                layout: layout,
                bottom: bottom,
                padHidden: _stage != _Stage.ready,
                inAir: _sky.inAir,
                onDayChanged: _setDay,
                onEvent: (event) => _editEvent(_day, event),
                onTick: (event) => _tick(_day, event),
                onAdd: () => _editEvent(_day),
              ),
              CalendarView.week => WeekView(
                key: ValueKey((CalendarView.week, context.language)),
                model: _model,
                thumbs: _thumbs,
                places: _places[_view]!,
                start: _start,
                day: _day,
                today: _today,
                top: top,
                bottom: bottom,
                onMonth: _showMonth,
                onOpen: _open,
                onEvent: _editEvent,
                onTick: _tick,
              ),
              CalendarView.month => MonthView(
                key: ValueKey((CalendarView.month, context.language)),
                model: _model,
                thumbs: _thumbs,
                places: _places[_view]!,
                start: _start,
                day: _day,
                today: _today,
                top: top,
                bottom: bottom,
                onMonth: _showMonth,
                onOpen: _open,
              ),
            },
          ),
        ),
        // Lists fade out under the buttons.
        if (hasList)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: top + 6,
            child: const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [.6, 1],
                    colors: [AppColors.desk, Color(0x00E9EDE5)],
                  ),
                ),
              ),
            ),
          ),
        if (hasList) header,
        Positioned(
          left: 0,
          right: 0,
          bottom: safe.bottom + 8,
          child: Center(
            child: ViewSwitch(view: _view, onChanged: _show),
          ),
        ),
        Positioned.fill(child: _sky.build()),
      ],
    );
    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _reveal,
            builder: (context, child) {
              // The introduction has to be gone before the buttons come.
              final shown = Interval(
                _stage == _Stage.intro ? .55 : 0,
                1,
                curve: Curves.easeOut,
              ).transform(_reveal.value);
              return Opacity(
                opacity: shown,
                child: Transform.translate(
                  offset: Offset(0, 18 * (1 - shown)),
                  child: child,
                ),
              );
            },
            child: IgnorePointer(
              ignoring: _stage != _Stage.ready,
              child: ExcludeSemantics(
                excluding: _stage == _Stage.intro,
                child: calendar,
              ),
            ),
          ),
        ),
        if (_stage == _Stage.opening) ...[
          Positioned.fromRect(
            rect: layout.pad,
            child: PadOpening(
              model: _model,
              today: _today,
              pad: layout.pad,
              time: _opening,
            ),
          ),
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _ready,
            ),
          ),
        ],
        if (_stage == _Stage.intro)
          Positioned.fill(
            child: Intro(
              model: _model,
              today: _today,
              homePad: layout.pad,
              leaving: _reveal,
              onDone: _leaveIntro,
            ),
          ),
      ],
    );
  }

  void _showMonth(DateTime month) {
    if (month.year == _shownMonth.year && month.month == _shownMonth.month) {
      return;
    }
    setState(() => _shownMonth = month);
  }

  Widget _header() {
    final isDay = _view == CalendarView.day;
    return SizedBox(
      height: 48,
      child: NavigationToolbar(
        middleSpacing: 8,
        leading: ButtonPill(
          children: [
            RoundButton(
              icon: CuteIcon.palette,
              label: context.words.customizePages,
              onPressed: _customize,
            ),
          ],
        ),
        middle: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              context.language.monthYear(_shownMonth),
              maxLines: 1,
              style: context.title(20),
            ),
            if (isDay && _day != _today)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _setDay(_today),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 2,
                  ),
                  child: Text(
                    context.words.backToToday,
                    style: context.plain(
                      12,
                      height: 1.2,
                      color: AppColors.accent,
                      weight: 700,
                    ),
                  ),
                ),
              ),
          ],
        ),
        trailing: ButtonPill(
          children: [
            if (isDay)
              RoundButton(
                icon: CuteIcon.brush,
                label: context.words.decoratePage,
                onPressed: _decorate,
              ),
            RoundButton(
              icon: CuteIcon.add,
              label: context.words.addEvent,
              onPressed: () => _editEvent(_day),
            ),
          ],
        ),
      ),
    );
  }
}
