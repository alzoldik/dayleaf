import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/features/home/presentation/widgets/pad_opening.dart';
import 'package:dayleaf/features/intro/presentation/intro.dart';
import 'package:dayleaf/features/tear/presentation/tear_pad.dart';

import '../../support/app.dart';

void main() {
  setUpAll(loadFonts);

  testWidgets('the pages stop on today and the calendar can be used', (
    tester,
  ) async {
    await openApp(tester, settle: false);
    await tester.pump();
    await tester.pump();
    expect(find.byType(PadOpening), findsOneWidget);
    expect(find.byType(Intro), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(PadOpening), findsNothing);
    await tester.tap(find.text('Haircut'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Delete'), findsOneWidget);
  });

  testWidgets('a tap skips the opening', (tester) async {
    await openApp(tester, settle: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tapAt(const Offset(200, 500));
    await tester.pump();
    expect(find.byType(PadOpening), findsNothing);
    expect(find.byType(TearPad), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Haircut'), findsOneWidget);
  });

  testWidgets('with reduced motion there is no opening', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await openApp(tester, settle: false);
    await tester.pump();
    await tester.pump();
    expect(find.byType(PadOpening), findsNothing);
    expect(find.byType(TearPad), findsOneWidget);
  });
}
