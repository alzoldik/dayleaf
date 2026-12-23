import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/l10n/words.dart';
import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/looks/looks.dart';
import 'package:dayleaf/shared/dates.dart';
import 'package:dayleaf/shared/language.dart';

import '../support/app.dart';

/// How well something can be read on something else, from 1 to 21.
double _contrast(Color ink, Color paper) {
  final light = paper.computeLuminance() + .05;
  final dark = Color.alphaBlend(ink, paper).computeLuminance() + .05;
  return max(light, dark) / min(light, dark);
}

Future<Uint8List> _pixels(void Function(Canvas canvas) draw) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final image = await recorder.endRecording().toImage(
    leafSize.width.toInt(),
    leafSize.height.toInt(),
  );
  return Uint8List.sublistView((await image.toByteData())!);
}

LeafStyle _with(LeafStyle style, Set<LeafPart> parts) => LeafPart.values.fold(
  style,
  (style, part) =>
      style.withPart(part, style[part].copyWith(visible: parts.contains(part))),
);

void main() {
  setUpAll(loadFonts);

  test('everything in a calendar has its own name in both languages', () {
    for (final language in Language.values) {
      final words = lookupWords(language.locale);
      void expectNames(String what, Iterable<String> names) {
        expect(names, everyElement(isNotEmpty), reason: what);
        expect(names.toSet(), hasLength(names.length), reason: what);
      }

      expectNames('calendars', [
        for (final look in Look.values) words.calendarName(look.name),
      ]);
      // A page can have pieces of all calendars.
      expectNames('stickers', [
        for (final look in Look.values)
          for (final one in look.kit.stickers) words.stickerName(one.name),
      ]);
      expectNames('tapes', [
        for (final look in Look.values)
          for (final one in look.kit.tapes) words.tapeName(one.name),
      ]);
      for (final Look(:kit, :name) in Look.values) {
        expectNames('colours of $name', [
          for (final one in LeafColor.values)
            words.colorName(kit.sheet(one).name),
        ]);
        expectNames('papers of $name', [
          for (final one in LeafPaper.values) words.paperName(kit.nameOf(one)),
        ]);
        expectNames('hands of $name', [
          for (final one in kit.hands) words.lettersName(one.name),
        ]);
      }
    }
  });

  test('all pieces are known by their names, and guests are among them', () {
    for (final Look(:kit) in Look.values) {
      expect(kit.stickers, hasLength(12));
      expect(kit.tapes, hasLength(8));
      for (final sticker in kit.stickers) {
        expect(stickerNamed(sticker.name), same(sticker));
      }
      for (final tape in kit.tapes) {
        expect(tapeNamed(tape.name), same(tape));
      }
      expect(kit.stickers.map((one) => one.name), containsAll(kit.guests));
    }
  });

  for (final look in Look.values) {
    test('words can be read in ${look.name}', () {
      final kit = look.kit;
      void expectReadable(String what, Color ink, Color on, double least) =>
          expect(_contrast(ink, on), greaterThan(least), reason: what);

      final note = kit.note;
      for (final (where, colors, paper) in [
        ('desk', kit.colors, kit.colors.desk),
        ('note', note.colors, note.paper),
      ]) {
        final chosen = Color.alphaBlend(colors.chosen, paper);
        for (final on in [paper, colors.card, chosen]) {
          expectReadable('$where: ink on $on', colors.ink, on, 7);
        }
        expectReadable('$where: soft', colors.soft, paper, 4);
        expectReadable('$where: button', colors.onAction, colors.action, 4.4);
        expectReadable('$where: picked', colors.onPicked, colors.picked, 4.4);
        expectReadable('$where: turned on', colors.onCloth, colors.cloth, 4.4);
      }
      for (final card in [note.cards.$1, note.cards.$2]) {
        expectReadable('time', note.cardInk ?? note.colors.ink, card, 7);
      }
      for (final tint in EventTint.values) {
        final task = kit.task(tint);
        expectReadable('${tint.name}: name', task.text, task.paper, 5.5);
        expectReadable('${tint.name}: time', task.ink, task.paper, 4.3);
        final done = kit.fade(task, 1);
        expectReadable('${tint.name}: done', done.text, task.paper, 3);
      }
      for (final color in LeafColor.values) {
        final sheet = kit.sheet(color);
        expectReadable(sheet.name, sheet.ink, sheet.paper, 7);
        final small = sheet.ink.withValues(alpha: kit.smallPrint);
        expectReadable('${sheet.name}: small', small, sheet.paper, 3.8);
      }
      final world = kit.world.colors;
      expectReadable('introduction', world.onButton, world.button, 4.4);
    });
  }

  for (final look in Look.values.skip(1)) {
    for (final language in Language.values) {
      test(
        'no number of ${look.name} hides a drawing, ${language.name}',
        () async {
          final style = const LeafStyle().inLook(look).inLanguage(language);
          Future<Uint8List> page(int number, Set<LeafPart> parts) => _pixels(
            (canvas) => paintLeaf(
              canvas,
              DateTime(2026, 7, number),
              _with(style, parts),
              const [],
            ),
          );
          final empty = await page(1, const {});
          // The widest ones.
          final numbers = [
            for (final number in [20, 23, 24, 28, 30])
              await page(number, const {LeafPart.number}),
          ];
          // In as many days all drawings were on both sides.
          for (var i = 0; i < 24; i++) {
            final art = await _pixels(
              (canvas) => look.kit.paintDayArt(
                canvas,
                addDays(DateTime(2026, 7, 1), i),
                style.sheet,
                language,
              ),
            );
            var drawn = 0;
            final hidden = List.filled(numbers.length, 0);
            for (var at = 0; at < art.length; at += 4) {
              if (art[at + 3] < 150) continue;
              drawn++;
              for (final (n, number) in numbers.indexed) {
                if ((number[at + 1] - empty[at + 1]).abs() > 60) hidden[n]++;
              }
            }
            expect(hidden.reduce(max) / drawn, lessThan(.04), reason: 'day $i');
          }
        },
      );
    }
  }
}
