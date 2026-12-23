import 'package:dayleaf/shared/dates.dart';
import 'package:dayleaf/shared/language.dart';

const _months = {
  Language.english: [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ],
  Language.arabic: [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ],
};

/// From Monday.
const _weekdays = {
  Language.english: [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ],
  Language.arabic: [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ],
};

/// Dates and times as each language writes them.
extension DateWords on Language {
  /// Any text with numbers, in the digits of the language.
  String digits(Object text) => !isArabic
      ? '$text'
      : '$text'.replaceAllMapped(
          RegExp('[0-9]'),
          (digit) => String.fromCharCode(0x660 + int.parse(digit[0]!)),
        );

  String monthName(DateTime day) => _months[this]![day.month - 1];

  /// Jul, or month 7: Arabic does not shorten the names of months.
  String shortMonth(DateTime day) =>
      isArabic ? 'شهر ${digits(day.month)}' : monthName(day).substring(0, 3);

  String weekdayName(DateTime day) => _weekdays[this]![day.weekday - 1];

  /// Tue, or the name without its article.
  String shortWeekday(DateTime day) => isArabic
      ? weekdayName(day).substring(2)
      : weekdayName(day).substring(0, 3);

  /// One letter for each day, in the order of the week.
  List<String> get weekLetters => isArabic
      ? const ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج']
      : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  int get firstWeekday => isArabic ? DateTime.saturday : DateTime.monday;

  /// July 2026
  String monthYear(DateTime day) => '${monthName(day)} ${digits(day.year)}';

  /// 21 July
  String dayMonth(DateTime day) => '${digits(day.day)} ${monthName(day)}';

  /// Tuesday, 21 July
  String longDay(DateTime day) =>
      '${weekdayName(day)}${isArabic ? '،' : ','} ${dayMonth(day)}';

  /// 18–24 July, or both months when the week lies across two.
  String weekRange(DateTime first) {
    final last = addDays(first, 6);
    return first.month == last.month
        ? '${digits(first.day)}–${dayMonth(last)}'
        : '${dayMonth(first)} – ${dayMonth(last)}';
  }

  String get am => isArabic ? 'ص' : 'AM';
  String get pm => isArabic ? 'م' : 'PM';

  /// Minutes after midnight as 7:30 and AM, for where the two are apart.
  ({String time, String half}) clockParts(int minutes) => (
    time: digits(
      '${hourOnClock(minutes)}:${'${minutes % 60}'.padLeft(2, '0')}',
    ),
    half: minutes < 12 * 60 ? am : pm,
  );

  /// Minutes after midnight as 7:30 AM. The space keeps the two on one line.
  String clock(int minutes) {
    final (:time, :half) = clockParts(minutes);
    return '$time\u00A0$half';
  }

  /// As 9:30–10:15 AM, or 11:30 AM–12:15 PM when noon is in between.
  String clockRange(int start, int end) {
    final from = clockParts(start);
    return from.half == clockParts(end).half
        ? '${from.time}–${clock(end)}'
        : '${clock(start)}–${clock(end)}';
  }
}
