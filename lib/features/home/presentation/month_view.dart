import 'dart:math';

import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/leaf/presentation/leaf_thumbs.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';
import 'package:dayleaf/shared/date_words.dart';
import 'package:dayleaf/shared/dates.dart';
import 'package:dayleaf/shared/language.dart';

/// Months before and after the day the list opened with.
const _reach = 36;
const _header = 118.0;
const _gap = 5.0;
const _side = 16.0;

class MonthView extends StatefulWidget {
  const MonthView({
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
  final ValueChanged<DateTime> onMonth;
  final void Function(DateTime day, Rect from) onOpen;

  @override
  State<MonthView> createState() => _MonthViewState();
}

class _MonthViewState extends State<MonthView> {
  late final DateTime _first = DateTime(
    widget.start.year,
    widget.start.month - _reach,
  );
  ScrollController? _scroll;
  double _width = 0;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  DateTime _month(int index) => DateTime(_first.year, _first.month + index);

  double get _cellWidth => (_width - _side * 2 - _gap * 6) / 7;
  double get _cellHeight => _cellWidth / leafSize.aspectRatio + _gap;

  /// Days of the first week that belong to the month before.
  int _blanks(DateTime month) =>
      daysBetween(weekStartOf(month, context.language.firstWeekday), month);

  double _height(int index) {
    final month = _month(index);
    final cells = _blanks(month) + daysInMonth(month.year, month.month);
    return _header + (cells / 7).ceil() * _cellHeight + 18;
  }

  double _topOf(int index) {
    var top = 0.0;
    for (var i = 0; i < index; i++) {
      top += _height(i);
    }
    return top;
  }

  /// The month from its name on, or further down when the day would not show.
  double _startOffset(double room) {
    final row = (_blanks(_month(_reach)) + widget.start.day - 1) ~/ 7;
    final end = _header + (row + 1) * _cellHeight;
    return _topOf(_reach) + max(0, end - room);
  }

  void _scrolled() {
    var left = _scroll!.offset + 60;
    var index = 0;
    while (index < _reach * 2 && left > _height(index)) {
      left -= _height(index++);
    }
    widget.onMonth(_month(index));
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = max(0.0, (constraints.maxWidth - 560) / 2);
      final width = constraints.maxWidth - side * 2;
      if (width != _width) {
        _width = width;
        // Heights follow the width, so the place in the list is found again.
        final old = _scroll;
        if (old != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
        }
        _scroll = ScrollController(
          initialScrollOffset: _startOffset(
            constraints.maxHeight - widget.top - widget.bottom,
          ),
        )..addListener(_scrolled);
      }
      return ListView.builder(
        key: ValueKey(width),
        controller: _scroll,
        padding: EdgeInsets.fromLTRB(side, widget.top, side, widget.bottom),
        itemCount: _reach * 2 + 1,
        itemExtentBuilder: (i, _) => i <= _reach * 2 ? _height(i) : null,
        itemBuilder: (context, index) => _buildMonth(_month(index)),
      );
    },
  );

  Widget _buildMonth(DateTime month) {
    final model = widget.model;
    final blank = _blanks(month);
    final language = context.language;
    return Stack(
      children: [
        PositionedDirectional(
          start: 20,
          // Letters of Arabic months reach higher.
          top: language.isArabic ? 4 : 14,
          child: Text(language.digits(month.year), style: context.title(17)),
        ),
        PositionedDirectional(
          start: 19,
          top: language.isArabic ? 26 : 32,
          child: Text(
            language.monthName(month),
            style: context.title(48, height: 1, italic: false),
          ),
        ),
        for (var i = 0; i < 7; i++)
          PositionedDirectional(
            start: _side + i * (_cellWidth + _gap),
            width: _cellWidth,
            top: _header - 22,
            child: Text(
              language.weekLetters[i],
              textAlign: TextAlign.center,
              style: context.plain(11, color: context.colors.soft, weight: 600),
            ),
          ),
        for (var i = 0; i < daysInMonth(month.year, month.month); i++)
          PositionedDirectional(
            start: _side + (blank + i) % 7 * (_cellWidth + _gap),
            top: _header + (blank + i) ~/ 7 * _cellHeight,
            width: _cellWidth,
            child: Builder(
              builder: (context) {
                final day = addDays(month, i);
                return LeafThumb(
                  model: model,
                  thumbs: widget.thumbs,
                  places: widget.places,
                  day: day,
                  isToday: day == widget.today,
                  isPicked: day == widget.day,
                  label: language.dayMonth(day),
                  onOpen: widget.onOpen,
                );
              },
            ),
          ),
      ],
    );
  }
}
