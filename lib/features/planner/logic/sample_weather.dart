import 'dart:math';

import 'package:dayleaf/shared/dates.dart';
import 'package:dayleaf/shared/language.dart';

enum Sky { sun, partly, cloud, rain }

typedef DayWeather = ({Sky sky, int high, int low, int sunrise, int sunset});

/// Made-up weather that is the same every time for the same day. A real service
/// can replace this function. Sunrise and sunset are worked out for Cairo.
DayWeather sampleWeather(DateTime day) {
  final random = Random(day.year * 1000 + day.month * 50 + day.day);
  final season = cos((day.month - 7 + day.day / 30) / 12 * 2 * pi);
  final high = (26 + 9 * season + random.nextDouble() * 5 - 2).round();
  final roll = random.nextDouble() + season * .3;
  final (sunrise, sunset) = _sun(day);
  return (
    sky: switch (roll) {
      > .55 => Sky.sun,
      > .25 => Sky.partly,
      > 0 => Sky.cloud,
      _ => Sky.rain,
    },
    high: high,
    low: high - 8 - random.nextInt(4),
    sunrise: sunrise,
    sunset: sunset,
  );
}

String sampleCity(Language language) => language.isArabic ? 'القاهرة' : 'Cairo';

(int, int) _sun(DateTime day) {
  const latitude = 30.04 * pi / 180;
  final turn = 2 * pi * (daysBetween(DateTime(day.year), day) - 80) / 365;
  final tilt = 23.44 * pi / 180 * sin(turn);
  final half = acos(-tan(latitude) * tan(tilt)) * 720 / pi;
  final equation = 9.9 * sin(2 * turn) - 7.5 * cos(turn) - 1.5 * sin(turn);
  final noon = 715 - equation + (_isSummerTime(day) ? 60 : 0);
  return ((noon - half - 3).round(), (noon + half + 3).round());
}

/// In Egypt, from the last Friday of April to the last Thursday of October.
bool _isSummerTime(DateTime day) {
  DateTime last(int month, int weekday) {
    final end = DateTime(day.year, month + 1, 0);
    return addDays(end, -((end.weekday - weekday) % 7));
  }

  return !day.isBefore(last(4, DateTime.friday)) &&
      !day.isAfter(last(10, DateTime.thursday));
}
