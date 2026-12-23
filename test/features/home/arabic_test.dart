import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/features/home/presentation/widgets/event_card.dart';
import 'package:dayleaf/features/intro/presentation/intro.dart';
import 'package:dayleaf/features/planner/data/journal.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/tear/presentation/tear_pad.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

import '../../support/app.dart';

const _arabic = Language.arabic;

void main() {
  setUpAll(loadFonts);

  for (final size in const [
    Size(430, 932),
    Size(375, 667),
    Size(320, 568),
    Size(834, 1194),
    Size(1194, 834),
    Size(852, 393),
  ]) {
    testWidgets('in Arabic every screen fits ${size.width}×${size.height}', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openApp(tester, size: size, phone: _arabic);
      Future<void> press(Finder what) async {
        await tester.tap(what);
        await tester.pumpAndSettle();
      }

      await press(find.text('الأسبوع'));
      expect(find.text('١٨–٢٤ يوليو'), findsOneWidget);
      await press(find.text('الشهر'));
      expect(find.text('يوليو'), findsWidgets);
      await press(find.text('اليوم'));
      await press(find.byTooltip('زيّن هذه الورقة'));
      for (final tool in ['نص', 'شرائط', 'رسم', 'ملصقات']) {
        await press(find.text(tool));
      }
      await press(find.byTooltip('إغلاق'));
      await press(find.byTooltip('خصّص الأوراق'));
      await press(find.text('التالي'));
      await press(find.text('التالي'));
      await press(find.text('حفظ'));
      await press(find.byTooltip('أضف موعدًا'));
      expect(find.text('ما الخطة؟'), findsOneWidget);
    });
  }

  testWidgets('reading starts on the right', (tester) async {
    await openApp(tester, phone: _arabic, size: const Size(1194, 834));
    final pad = tester.getCenter(find.byType(TearPad));
    expect(pad.dx, greaterThan(tester.getCenter(find.text('قص الشعر')).dx));
    expect(
      tester.getCenter(find.byTooltip('خصّص الأوراق')).dx,
      greaterThan(tester.getCenter(find.byTooltip('أضف موعدًا')).dx),
    );
  });

  testWidgets('the language is chosen in the app and stays', (tester) async {
    final store = await openApp(tester, store: MemoryStore(const Journal()));
    await tester.tap(find.byTooltip('Customize pages'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('اللون'), findsOneWidget);
    expect(store.saved!.language, _arabic);
    await tester.tap(find.byTooltip('إغلاق'));
    await tester.pumpAndSettle();
    expect(find.text('يوليو ٢٠٢٦'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    // The phone is still in English.
    await openApp(tester, store: MemoryStore(store.saved));
    expect(find.text('يوليو ٢٠٢٦'), findsOneWidget);
  });

  testWidgets('a new user can change it before anything else', (tester) async {
    final store = MemoryStore.fresh();
    await openApp(tester, store: store, settle: false);
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 40));
    }
    await tester.tap(find.text('العربية'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('ورقة لكل يوم'), findsOneWidget);
    expect(store.saved, isNull);
    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();
    expect(find.byType(Intro), findsNothing);
    // The samples were written for the new language too.
    expect(find.text('قص الشعر'), findsOneWidget);
    expect(store.saved!.language, _arabic);
  });

  testWidgets('what the user wrote keeps its own letters', (tester) async {
    await openApp(tester, store: MemoryStore(const Journal()));
    Future<void> add(String title) async {
      await tester.tap(find.byTooltip('Add an event'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, title);
      await tester.pump();
      await tester.tap(find.text('Add to day'));
      await tester.pumpAndSettle();
    }

    await add('قهوة مع نور');
    await add('Dentist');
    Text card(String title) => tester.widget(
      find.descendant(of: find.byType(EventCard), matching: find.text(title)),
    );
    expect(card('قهوة مع نور').textDirection, TextDirection.rtl);
    expect(
      card('قهوة مع نور').style!.fontFamily,
      Lettering.hand.family(_arabic),
    );
    expect(card('Dentist').textDirection, TextDirection.ltr);
  });

  test('parts change sides with the language unless they were moved', () {
    const page = LeafStyle(language: _arabic);
    expect(page[LeafPart.weather].center, const Offset(340 - 62, 288));
    final hidden = page.withPart(
      LeafPart.weather,
      page[LeafPart.weather].copyWith(visible: false),
    );
    final english = hidden.inLanguage(Language.english);
    expect(english[LeafPart.weather].center, const Offset(62, 288));
    expect(english[LeafPart.weather].visible, isFalse);

    final moved = page.withPart(
      LeafPart.weather,
      const PartStyle(Offset(100, 100)),
    );
    for (final language in Language.values) {
      expect(
        moved.inLanguage(language)[LeafPart.weather].center,
        const Offset(100, 100),
      );
    }
  });
}
