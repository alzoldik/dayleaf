import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/home/logic/week_rows.dart';
import 'package:dayleaf/features/home/presentation/widgets/event_card.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/leaf/presentation/leaf_thumbs.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';
import 'package:dayleaf/features/planner/logic/sample_weather.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/date_words.dart';
import 'package:dayleaf/shared/dates.dart';
import 'package:dayleaf/shared/language.dart';

/// Weeks before and after the day the list opened with.
const _reach = 104;

class WeekView extends StatefulWidget {
  const WeekView({
    super.key,
    required this.model,
    required this.thumbs,
    required this.places,
    required this.start,
    required this.day,
    required this.today,
    required this.top,
    required this.bottom,
    required this.onMonth,
    required this.onOpen,
    required this.onEvent,
    required this.onTick,
  });

  final JournalModel model;
  final LeafThumbs thumbs;
  final LeafPlaces places;

  /// The day the list opens at.
  final DateTime start;

  /// The day the user is on.
  final DateTime day;
  final DateTime today;
  final double top;
  final double bottom;

  /// The month at the top of the list, as it scrolls.
  final ValueChanged<DateTime> onMonth;
  final void Function(DateTime day, Rect from) onOpen;
  final void Function(DateTime day, DayEvent event) onEvent;
  final void Function(DateTime day, DayEvent event) onTick;

  @override
  State<WeekView> createState() => _WeekViewState();
}

class _WeekViewState extends State<WeekView> {
  late final DateTime _first = addDays(
    weekStartOf(widget.start, context.language.firstWeekday),
    -7 * _reach,
  );
  late WeekRows _rows;
  ScrollController? _scroll;
  double _textScale = 0;

  @override
  void initState() {
    super.initState();
    widget.model.addListener(_measure);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scale = MediaQuery.textScalerOf(context).scale(100) / 100;
    if (scale == _textScale) return;
    _textScale = scale;
    _measure();
    _scroll ??= ScrollController(
      initialScrollOffset: _rows.offsetFor(
        widget.start,
        MediaQuery.sizeOf(context).height - widget.top - widget.bottom,
      ),
    )..addListener(_scrolled);
  }

  @override
  void dispose() {
    widget.model.removeListener(_measure);
    _scroll?.dispose();
    super.dispose();
  }

  void _measure() => setState(
    () => _rows = WeekRows(
      first: _first,
      weeks: _reach * 2 + 1,
      events: [
        for (var i = 0; i < (_reach * 2 + 1) * 7; i++)
          widget.model.eventsOn(addDays(_first, i)).length,
      ],
      textScale: _textScale,
    ),
  );

  void _scrolled() => widget.onMonth(
    addDays(_first, _rows.weekAt(_scroll!.offset + 40) * 7 + 3),
  );

  @override
  Widget build(BuildContext context) => ListView.builder(
    controller: _scroll,
    padding: EdgeInsets.fromLTRB(0, widget.top, 0, widget.bottom),
    itemCount: _rows.tops.length,
    itemExtentBuilder: (i, _) =>
        i < _rows.heights.length ? _rows.heights[i] : null,
    itemBuilder: (context, week) {
      final first = addDays(_first, week * 7);
      final language = context.language;
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: weekHeader * _textScale,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Align(
                    alignment: AlignmentDirectional.bottomStart,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        // Weeks have no numbers in Arabic calendars.
                        language.isArabic
                            ? language.weekRange(first)
                            : context.words.weekTitle('${weekNumber(first)}'),
                        style: context.title(
                          language.isArabic ? 36 : 46,
                          height: 1,
                          italic: false,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              for (var i = 0; i < 7; i++) _day(addDays(first, i)),
            ],
          ),
        ),
      );
    },
  );

  Widget _day(DateTime day) {
    final model = widget.model;
    final events = model.eventsOn(day);
    final weather = sampleWeather(day);
    return SizedBox(
      height: _rows.dayHeight(events.length),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: dayPadding,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 78,
              child: LeafThumb(
                model: model,
                thumbs: widget.thumbs,
                places: widget.places,
                day: day,
                isToday: day == widget.today,
                isPicked: day == widget.day,
                label: context.language.longDay(day),
                onOpen: widget.onOpen,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: events.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Text(
                        context.language.weekdayName(day),
                        style: context.title(18, color: context.colors.soft),
                      ),
                    )
                  : Column(
                      children: [
                        for (final (i, event) in events.indexed) ...[
                          if (i > 0) SizedBox(height: eventGap * _textScale),
                          SizedBox(
                            height: eventHeight * _textScale,
                            child: EventCard(
                              event: event,
                              compact: true,
                              isDone: event.isDoneOn(day),
                              onTap: () => widget.onEvent(day, event),
                              onTick: () => widget.onTick(day, event),
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
            SizedBox(
              width: 44,
              child: Column(
                children: [
                  CuteIconView(skyIcon(weather.sky), size: 30),
                  Text(
                    context.language.digits('${weather.high}°'),
                    style: context.plain(12, color: context.colors.soft),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
