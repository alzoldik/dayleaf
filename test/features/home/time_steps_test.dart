import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/features/home/logic/time_steps.dart';

void main() {
  test('hours stop at the ends of the day', () {
    expect(stepHour(9 * 60 + 30, 1), 10 * 60 + 30);
    expect(stepHour(23 * 60 + 15, 1), 23 * 60 + 15);
    expect(stepHour(15, -1), 15);
  });

  test('minutes go to the next five and around within the hour', () {
    expect(stepMinute(9 * 60 + 30, 1), 9 * 60 + 35);
    expect(stepMinute(9 * 60 + 32, 1), 9 * 60 + 35);
    expect(stepMinute(9 * 60 + 32, -1), 9 * 60 + 30);
    expect(stepMinute(9 * 60 + 55, 1), 9 * 60);
    expect(stepMinute(9 * 60, -1), 9 * 60 + 55);
  });

  test('AM and PM swap without changing the number', () {
    expect(swapHalf(9 * 60 + 30), 21 * 60 + 30);
    expect(swapHalf(21 * 60 + 30), 9 * 60 + 30);
    expect(swapHalf(0), 12 * 60);
  });

  test('a new event is not in the past', () {
    final day = DateTime(2026, 7, 21);
    int at(int hour) => firstStart(day, day.add(Duration(hours: hour)));
    expect([at(6), at(9), at(15), at(23)], [540, 600, 960, 23 * 60]);
    expect(firstStart(DateTime(2026, 7, 22), DateTime(2026, 7, 21, 15)), 540);
  });
}
