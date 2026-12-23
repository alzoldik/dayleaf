import 'package:dayleaf/shared/dates.dart';

const eventHeight = 50.0;
const eventGap = 5.0;
const weekHeader = 74.0;
const dayPadding = 9.0;
const dayMinHeight = 76.0;

/// Heights of the weeks, known before they are built, so the list can open at
/// any week and the title can follow the scroll.
class WeekRows {
  WeekRows({
    required this.first,
    required int weeks,
    required this.events,
    double textScale = 1,
  }) : scale = textScale {
    var top = 0.0;
    for (var week = 0; week < weeks; week++) {
      tops.add(top);
      top += weekHeader * textScale;
      for (var day = 0; day < 7; day++) {
        top += dayHeight(events[week * 7 + day]);
      }
      heights.add(top - tops.last);
    }
  }

  /// The first day of the first week.
  final DateTime first;

  /// How many there are on each day.
  final List<int> events;
  final double scale;
  final List<double> tops = [];
  final List<double> heights = [];

  double dayHeight(int events) {
    final cards = events * (eventHeight + eventGap) - eventGap;
    return (cards > dayMinHeight ? cards : dayMinHeight) * scale +
        dayPadding * 2;
  }

  int weekOf(DateTime day) =>
      (daysBetween(first, day) ~/ 7).clamp(0, tops.length - 1);

  /// The week from its title on, or further down when the day would not show.
  double offsetFor(DateTime day, double room) {
    final week = weekOf(day);
    var end = weekHeader * scale;
    for (var i = week * 7; i <= daysBetween(first, day); i++) {
      end += dayHeight(events[i]);
    }
    return tops[week] + (end > room ? end - room : 0);
  }

  int weekAt(double offset) {
    var low = 0;
    var high = tops.length - 1;
    while (low < high) {
      final middle = (low + high + 1) ~/ 2;
      tops[middle] <= offset ? low = middle : high = middle - 1;
    }
    return low;
  }
}
