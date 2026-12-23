import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/shared/date_words.dart';
import 'package:dayleaf/shared/dates.dart';
import 'package:dayleaf/shared/language.dart';

void main() {
  // The space between the number and its half of the day must not break.
  String at(int hour, [int minute = 0]) =>
      Language.english.clock(hour * 60 + minute).replaceAll('\u00A0', ' ');

  test('the clock has twelve hours, and noon and midnight are 12', () {
    expect(at(0), '12:00 AM');
    expect(at(0, 5), '12:05 AM');
    expect(at(1), '1:00 AM');
    expect(at(11, 59), '11:59 AM');
    expect(at(12), '12:00 PM');
    expect(at(13, 30), '1:30 PM');
    expect(at(23, 59), '11:59 PM');
    expect(Language.english.clock(540), contains('\u00A0'));
  });

  test('a range says AM or PM once when both ends share it', () {
    String range(int from, int to) =>
        Language.english.clockRange(from, to).replaceAll('\u00A0', ' ');
    expect(range(570, 615), '9:30–10:15 AM');
    expect(range(690, 735), '11:30 AM–12:15 PM');
    expect(range(720, 780), '12:00–1:00 PM');
  });

  test('Arabic has its own digits, names and halves of the day', () {
    const arabic = Language.arabic;
    expect(arabic.clock(9 * 60 + 30), '٩:٣٠\u00A0ص');
    expect(arabic.clockRange(690, 735), '١١:٣٠\u00A0ص–١٢:١٥\u00A0م');
    expect(arabic.longDay(DateTime(2026, 7, 21)), 'الثلاثاء، ٢١ يوليو');
    expect(arabic.monthYear(DateTime(2026, 7)), 'يوليو ٢٠٢٦');
    expect(arabic.shortWeekday(DateTime(2026, 7, 26)), 'أحد');
  });

  test('a week starts on Monday, or on Saturday in Arabic', () {
    final tuesday = DateTime(2026, 7, 21);
    DateTime start(Language language) =>
        weekStartOf(tuesday, language.firstWeekday);
    expect(start(Language.english), DateTime(2026, 7, 20));
    expect(start(Language.arabic), DateTime(2026, 7, 18));
    expect(
      weekStartOf(DateTime(2026, 7, 18), DateTime.saturday),
      DateTime(2026, 7, 18),
    );
    expect(Language.arabic.weekRange(DateTime(2026, 7, 18)), '١٨–٢٤ يوليو');
    expect(
      Language.arabic.weekRange(DateTime(2026, 8, 29)),
      '٢٩ أغسطس – ٤ سبتمبر',
    );
  });

  test('the language of a text is that of its first letter', () {
    expect(Language.ofText('٢ قهوة with Nour'), Language.arabic);
    expect(Language.ofText('Coffee مع نور'), Language.english);
    expect(Language.ofText('12:30 ☕'), isNull);
  });
}
