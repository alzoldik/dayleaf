import 'dart:ui';

import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/data/journal.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/shared/dates.dart';
import 'package:dayleaf/shared/language.dart';

/// How the ids of samples start.
const sampleId = 'sample-';

/// What the app opens with the first time, so no page starts empty.
Journal sampleJournal(DateTime today, [Language language = Language.english]) {
  String say(String english, String arabic) =>
      language.isArabic ? arabic : english;
  final monday = addDays(mondayOf(today), -7);
  var id = 0;
  DayEvent event(
    int day,
    int start,
    int length,
    String title,
    String place,
    EventTint tint, {
    bool weekly = false,
  }) => DayEvent(
    id: '$sampleId${id++}',
    day: addDays(monday, day),
    title: title,
    start: start,
    end: start + length,
    place: place,
    tint: tint,
    weekly: weekly,
  );

  return Journal(
    events: [
      event(
        0,
        570,
        30,
        say('Team catch-up', 'اجتماع الفريق'),
        say('Online', 'عن بُعد'),
        EventTint.sky,
        weekly: true,
      ),
      event(
        1,
        1050,
        60,
        say('Pottery class', 'حصة الفخار'),
        say('Clay House', 'بيت الطين'),
        EventTint.clay,
        weekly: true,
      ),
      event(
        2,
        450,
        45,
        say('Morning run', 'جري الصباح'),
        say('River path', 'ممشى النيل'),
        EventTint.leaf,
        weekly: true,
      ),
      event(
        3,
        780,
        60,
        say('Lunch with Nour', 'غداء مع نور'),
        say('Fig & Olive', 'تين وزيتون'),
        EventTint.sun,
        weekly: true,
      ),
      event(
        4,
        900,
        60,
        say('Design review', 'مراجعة التصميم'),
        say('Studio 2', 'استوديو ٢'),
        EventTint.plum,
        weekly: true,
      ),
      event(
        5,
        660,
        90,
        say('Farmers market', 'سوق الخضار'),
        '',
        EventTint.leaf,
        weekly: true,
      ),
      event(
        6,
        1080,
        60,
        say('Call home', 'مكالمة البيت'),
        '',
        EventTint.clay,
        weekly: true,
      ),
      for (var week = 0; week < 4; week++) ...[
        event(
          week * 7 + 1,
          660,
          45,
          say('Haircut', 'قص الشعر'),
          say('Salon Mimi', 'صالون ميمي'),
          EventTint.sky,
        ),
        event(
          week * 7 + 3,
          1050,
          60,
          say('Book club', 'نادي الكتاب'),
          say('Library', 'المكتبة'),
          EventTint.plum,
        ),
        event(
          week * 7 + 5,
          1140,
          120,
          say('Film night', 'سهرة فيلم'),
          say("Sam's place", 'عند سام'),
          EventTint.plum,
        ),
      ],
    ],
    pieces: {
      dayKey(addDays(today, 2)): [
        TapePiece(
          washi: 'gingham',
          length: 190,
          // On the side without the weather.
          place: language.isArabic
              ? const Placement(Offset(104, 262), angle: .09)
              : const Placement(Offset(236, 262), angle: -.09),
        ),
        const StickerPiece(
          sticker: 'plane',
          place: Placement(Offset(66, 118), scale: 1.2, angle: -.12),
        ),
        TextPiece(
          text: say('Pack!', 'الشنطة!'),
          color: 0xFFD9482B,
          place: const Placement(Offset(262, 96), scale: 1.3, angle: .12),
        ),
      ],
      dayKey(addDays(today, -2)): const [
        StickerPiece(
          sticker: 'cake',
          place: Placement(Offset(270, 190), scale: 1.3, angle: .1),
        ),
        TapePiece(
          washi: 'confetti',
          length: 150,
          place: Placement(Offset(82, 88), angle: -.4),
        ),
      ],
    },
  );
}
