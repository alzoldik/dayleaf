import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/features/home/logic/leaf_travel.dart';
import 'package:dayleaf/features/leaf/presentation/leaf_thumbs.dart';
import 'package:dayleaf/features/tear/presentation/tear_pad.dart';

import '../../support/app.dart';

Finder _picked() =>
    find.byWidgetPredicate((widget) => widget is LeafThumb && widget.isPicked);

Finder _thumb(DateTime day) => find.byWidgetPredicate(
  (widget) => widget is LeafThumb && widget.day == day,
);

Set<DateTime> _inAir(WidgetTester tester) =>
    tester.widget<LeafThumb>(find.byType(LeafThumb).first).places.inAir.value;

void main() {
  setUpAll(loadFonts);

  test('a page starts and ends exactly in its places', () {
    final flight = LeafFlight(
      day: testToday,
      from: const Rect.fromLTWH(18, 90, 390, 362.4),
      to: const Rect.fromLTWH(18, 500, 78, 72.5),
      delay: .1,
    );
    expect(flight.at(.05).rect, flight.from);
    final end = flight.at(.1 + LeafFlight.settling);
    expect(end, (rect: flight.to, angle: 0.0, lift: 0.0));
    // Nothing jumps when the spring is cut off.
    final before = flight.at(.1 + LeafFlight.settling - .001);
    expect((before.rect.center - flight.to.center).distance, lessThan(1.5));
    expect(before.angle, closeTo(0, 1e-9));
    // It goes a little too far, and not much.
    final widths = [for (var t = .1; t < .7; t += .01) flight.at(t).rect.width];
    final least = widths.reduce((a, b) => a < b ? a : b);
    expect(least, inInclusiveRange(78 * .8, 77.9));
  });

  testWidgets('the page of the day goes to its place and back', (tester) async {
    await openApp(tester);
    await tester.tap(find.text('Week'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_inAir(tester), {testToday});
    await tester.pumpAndSettle();
    expect(_inAir(tester), isEmpty);
    expect(tester.widget<LeafThumb>(_picked()).day, testToday);

    // The whole week goes on to the month.
    await tester.tap(find.text('Month'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_inAir(tester), hasLength(7));
    await tester.pumpAndSettle();
    expect(tester.widget<LeafThumb>(_picked()).day, testToday);

    await tester.tap(_thumb(DateTime(2026, 7, 9)));
    await tester.pumpAndSettle();
    expect(find.byType(TearPad), findsOneWidget);
    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();
    expect(find.text('Week 28'), findsOneWidget);
    expect(tester.widget<LeafThumb>(_picked()).day, DateTime(2026, 7, 9));
  });

  for (final size in const [Size(430, 932), Size(320, 568), Size(852, 393)]) {
    testWidgets('the last day of a week shows at once on ${size.width}', (
      tester,
    ) async {
      await openApp(tester, size: size);
      final sunday = DateTime(2026, 7, 26);
      await tester.tap(find.text('Month'));
      await tester.pumpAndSettle();
      final hidden = tester.getRect(_thumb(sunday)).bottom - size.height + 100;
      if (hidden > 0) {
        await tester.drag(find.byType(ListView), Offset(0, -hidden - 20));
        await tester.pumpAndSettle();
      }
      await tester.tap(_thumb(sunday));
      await tester.pumpAndSettle();
      for (final view in ['Week', 'Month']) {
        await tester.tap(find.text(view));
        await tester.pumpAndSettle();
        final place = tester.getRect(_picked());
        expect(place.top, greaterThan(54), reason: view);
        expect(place.bottom, lessThan(size.height - 66), reason: view);
        await tester.tap(find.text('Day'));
        await tester.pumpAndSettle();
      }
    });
  }

  testWidgets('a list that was scrolled away opens the month it shows', (
    tester,
  ) async {
    await openApp(tester);
    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -4200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    expect(find.text('August'), findsOneWidget);
    // The day the user is on stays the same.
    await tester.tap(find.text('Day'));
    await tester.pumpAndSettle();
    expect(find.text('Haircut'), findsOneWidget);
  });

  testWidgets('pages turn around in the middle of their way', (tester) async {
    await openApp(tester);
    for (final view in ['Week', 'Month', 'Day', 'Month', 'Week', 'Day']) {
      await tester.tap(find.text(view));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));
    }
    await tester.pumpAndSettle();
    expect(find.text('Haircut'), findsOneWidget);
    expect(tester.widget<TearPad>(find.byType(TearPad)).hidden, isFalse);
  });

  testWidgets('with reduced motion nothing flies', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await openApp(tester);
    await tester.tap(find.text('Week'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(_inAir(tester), isEmpty);
    expect(tester.widget<LeafThumb>(_picked()).places.ring.value, 1);
  });
}
