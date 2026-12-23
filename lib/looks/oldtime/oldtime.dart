import 'package:flutter/material.dart';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/features/leaf/art/washi.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/looks/look_colors.dart';
import 'package:dayleaf/looks/look_kit.dart';
import 'package:dayleaf/looks/oldtime/binding.dart';
import 'package:dayleaf/looks/oldtime/cover.dart';
import 'package:dayleaf/looks/oldtime/day_art.dart';
import 'package:dayleaf/looks/oldtime/desk.dart';
import 'package:dayleaf/looks/oldtime/guide.dart';
import 'package:dayleaf/looks/oldtime/icons.dart';
import 'package:dayleaf/looks/oldtime/paper.dart';
import 'package:dayleaf/looks/oldtime/shapes.dart';
import 'package:dayleaf/looks/oldtime/stamp.dart';
import 'package:dayleaf/looks/oldtime/stickers.dart';
import 'package:dayleaf/looks/oldtime/tapes.dart';
import 'package:dayleaf/looks/oldtime/tasks.dart';
import 'package:dayleaf/looks/oldtime/tray.dart';
import 'package:dayleaf/looks/oldtime/world.dart';
import 'package:dayleaf/looks/world.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

const _ink = Color(0xFF2A2018);
const _light = Color(0xFFFFF6E0);

const _colors = LookColors(
  desk: Color(0xFFA8C3B9),
  card: Color(0xFFFAF0D7),
  ink: _ink,
  soft: Color(0xFF54442F),
  line: Color(0xFFD9C8A0),
  cloth: poster,
  onCloth: _light,
  accent: Color(0xFFA8261D),
  picked: Color(0xFFEBD9AE),
  onPicked: _ink,
  chosen: Color(0xFFEBD9AE),
  faint: Color(0xFF8FAFA4),
  action: poster,
  onAction: _light,
  shadow: Color(0xFF2B2314),
);

/// Newsprint, tent patchwork and the radio in the next room.
class OldtimeKit extends LookKit {
  const OldtimeKit();

  @override
  LookColors get colors => _colors;

  @override
  LookLetters get letters => const LookLetters(
    title: Lettering.press,
    hand: Lettering.reed,
    plain: Lettering.news,
  );

  @override
  IconInks get icons => oldtimeIcons;

  @override
  OutlinedBorder shape([double size = 1]) => RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(7 * size),
    side: const BorderSide(color: Color(0xFF8A6B3F), width: 1.4),
  );

  @override
  OutlinedBorder pickedShape([double size = 1]) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(4 * size));

  @override
  void paintDesk(Canvas canvas, Size size, double margin) =>
      paintOldWall(canvas, size, margin);

  @override
  NoteKit get note => const NoteKit(
    colors: LookColors(
      desk: Color(0xFFF6EACB),
      card: Color(0xFFFFF9E8),
      ink: _ink,
      soft: Color(0xFF6B5740),
      line: Color(0xFFDCCBA0),
      cloth: poster,
      onCloth: _light,
      accent: Color(0xFFA8261D),
      picked: Color(0xFFEBD9AE),
      onPicked: _ink,
      chosen: Color(0xFFEBD9AE),
      faint: Color(0xFFDCCBA0),
      action: poster,
      onAction: _light,
      shadow: Color(0xFF2B2314),
    ),
    icons: oldtimeIcons,
    paper: Color(0xFFF6EACB),
    rule: Color(0x2B1F5E78),
    fold: Color(0xFFE2D0A2),
    below: (Color(0xFFD8C79C), Color(0xFFE9DAB3)),
    hole: Color(0xFF7F9E94),
    choice: Color(0xFFEBDDB6),
    writingLine: Color(0xFFB39B6C),
    hint: Color(0xFF84714F),
    cards: (Color(0xFFFFFBEE), Color(0xFFF7ECCF), Color(0xFFD9C79B)),
    cardEdges: (Color(0xFFCDB98A), Color(0xFFE3D3A9)),
    arrow: Color(0xFF9C8458),
    stampPaper: Color(0xFFFFF9E8),
    stampPlace: Color(0xFFB08B55),
    tape: tentmaker,
    slipTape: airmail,
    smallTape: ticket,
  );

  @override
  void paintTray(Canvas canvas, Size size) => paintInlaidBox(canvas, size);

  @override
  void paintBinding(Canvas canvas, double width, double height) =>
      paintPrintedCard(canvas, width, height);

  @override
  LeafSheet sheet(LeafColor color) => oldtimeSheet(color);

  @override
  String nameOf(LeafPaper paper) => oldtimePaperName(paper);

  @override
  void paintPaper(
    Canvas canvas,
    LeafColor color,
    LeafPaper paper, {
    bool small = false,
  }) => paintOldPaper(canvas, oldtimeSheet(color), paper, small: small);

  @override
  void paintDayArt(
    Canvas canvas,
    DateTime day,
    LeafSheet sheet,
    Language language,
  ) => paintOldArt(canvas, day, sheet as PrintSheet, language);

  @override
  IconInks iconsOn(LeafSheet sheet) => sheet.isDark ? indigoIcons : icons;

  @override
  PartFit fitOf(LeafPart part, Language language) => switch (part) {
    LeafPart.number => PartFit(size: language.isArabic ? 1.2 : 1),
    // It stands between the frame and the saying.
    LeafPart.weather => PartFit(shift: Offset(language.isArabic ? -8 : 8, -4)),
    _ => const PartFit(),
  };

  /// Fridays have always been red.
  @override
  Color? inkOf(DateTime day, LeafSheet sheet) =>
      day.weekday == DateTime.friday ? (sheet as PrintSheet).second : null;

  @override
  double get smallPrint => .7;

  @override
  TaskColors task(EventTint tint) => oldtimeTask(tint);

  @override
  void paintTask(
    Canvas canvas,
    Size size,
    EventTint tint, {
    double done = 0,
    required bool fromRight,
  }) => paintTicketTask(canvas, size, tint, done: done, fromRight: fromRight);

  @override
  void paintTint(
    Canvas canvas,
    Rect area,
    EventTint tint, {
    double scale = 1,
    bool quiet = false,
  }) => paintOldtimePrint(canvas, area, tint, scale: scale, quiet: quiet);

  @override
  ({Color box, Color tick}) get tick =>
      const (box: Color(0xFFFFF9E8), tick: poster);

  @override
  void paintStamp(Canvas canvas, Language language, double press) =>
      paintOfficeStamp(canvas, language, press);

  @override
  World get world => const OldtimeWorld();

  @override
  void paintCover(Canvas canvas) => paintOldtimeCover(canvas);

  @override
  void paintGuide(
    Canvas canvas,
    double width, {
    double seconds = 0,
    double flying = 0,
  }) => paintKite(canvas, width, seconds, flying);

  @override
  List<String> get guests => const [
    'tarboosh',
    'radio',
    'lantern',
    'tea',
    'gramophone',
    'cassette',
    'telephone',
  ];

  @override
  List<Sticker> get stickers => oldtimeStickers;

  @override
  List<Washi> get tapes => oldtimeTapes;

  @override
  List<TextLetters> get hands => const [
    TextLetters.press,
    TextLetters.serif,
    TextLetters.brush,
    TextLetters.round,
    TextLetters.poster,
  ];

  @override
  int get penColor => 0xFFB5281E;
}
