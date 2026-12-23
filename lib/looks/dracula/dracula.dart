import 'package:flutter/material.dart';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/features/leaf/art/washi.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/looks/dracula/binding.dart';
import 'package:dayleaf/looks/dracula/cover.dart';
import 'package:dayleaf/looks/dracula/day_art.dart';
import 'package:dayleaf/looks/dracula/desk.dart';
import 'package:dayleaf/looks/dracula/guide.dart';
import 'package:dayleaf/looks/dracula/icons.dart';
import 'package:dayleaf/looks/dracula/paper.dart';
import 'package:dayleaf/looks/dracula/stamp.dart';
import 'package:dayleaf/looks/dracula/stickers.dart';
import 'package:dayleaf/looks/dracula/tapes.dart';
import 'package:dayleaf/looks/dracula/tasks.dart';
import 'package:dayleaf/looks/dracula/tray.dart';
import 'package:dayleaf/looks/dracula/world.dart';
import 'package:dayleaf/looks/look_colors.dart';
import 'package:dayleaf/looks/look_kit.dart';
import 'package:dayleaf/looks/world.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

const _bone = Color(0xFFF4EBDB);

const _colors = LookColors(
  desk: Color(0xFF16131D),
  card: Color(0xFF2B2638),
  ink: _bone,
  soft: Color(0xFFB3AAC6),
  line: Color(0xFF433B57),
  cloth: Color(0xFF9C2236),
  onCloth: Color(0xFFFFF6EA),
  accent: Color(0xFFF2566A),
  picked: Color(0xFF571A28),
  onPicked: _bone,
  chosen: Color(0xFF571A28),
  faint: Color(0xFF4A4260),
  action: Color(0xFFB3283F),
  onAction: Color(0xFFFFF6EA),
  shadow: Color(0xFF07050C),
);

/// Black leather, wax and moonlight.
class DraculaKit extends LookKit {
  const DraculaKit();

  @override
  LookColors get colors => _colors;

  @override
  LookLetters get letters => const LookLetters(
    title: Lettering.gothic,
    hand: Lettering.brush,
    plain: Lettering.round,
  );

  @override
  IconInks get icons => draculaIcons;

  @override
  OutlinedBorder shape([double size = 1]) => BeveledRectangleBorder(
    borderRadius: BorderRadius.circular(13 * size),
    side: const BorderSide(color: Color(0xFF6E2A3C), width: 1.2),
  );

  @override
  OutlinedBorder pickedShape([double size = 1]) =>
      BeveledRectangleBorder(borderRadius: BorderRadius.circular(10 * size));

  @override
  void paintDesk(Canvas canvas, Size size, double margin) =>
      paintCrypt(canvas, size);

  @override
  NoteKit get note => const NoteKit(
    colors: LookColors(
      desk: Color(0xFF302842),
      card: Color(0xFF3C3352),
      ink: _bone,
      soft: Color(0xFFBDB3D2),
      line: Color(0xFF584C74),
      cloth: Color(0xFFB3283F),
      onCloth: Color(0xFFFFF6EA),
      accent: Color(0xFFFF6F81),
      picked: Color(0xFF6A2032),
      onPicked: _bone,
      chosen: Color(0xFF6A2032),
      faint: Color(0xFF584C74),
      action: Color(0xFFB3283F),
      onAction: Color(0xFFFFF6EA),
      shadow: Color(0xFF07050C),
    ),
    icons: draculaIcons,
    paper: Color(0xFF302842),
    rule: Color(0x1FCFC2EE),
    fold: Color(0xFF4B4066),
    below: (Color(0xFF1F1A2C), Color(0xFF272038)),
    hole: Color(0xFF100D18),
    choice: Color(0xFF443A5E),
    writingLine: Color(0xFF6D5F90),
    hint: Color(0xFFA095BC),
    cards: (Color(0xFF4A3F69), Color(0xFF3F355A), Color(0xFF6B5C92)),
    cardEdges: (Color(0xFF241D34), Color(0xFF332A4A)),
    arrow: Color(0xFFA99BD0),
    stampPaper: Color(0xFF43192A),
    stampPlace: Color(0xFF8E79C4),
    tape: velvet,
    slipTape: thorns,
    smallTape: cobweb,
  );

  @override
  void paintTray(Canvas canvas, Size size) => paintVelvetBox(canvas, size);

  @override
  void paintBinding(Canvas canvas, double width, double height) =>
      paintBlackLeather(canvas, width, height);

  @override
  Color get leafEdge => const Color(0x4DCFC2EE);

  @override
  LeafSheet sheet(LeafColor color) => draculaSheet(color);

  @override
  String nameOf(LeafPaper paper) => draculaPaperName(paper);

  @override
  void paintPaper(
    Canvas canvas,
    LeafColor color,
    LeafPaper paper, {
    bool small = false,
  }) => paintCryptPaper(canvas, draculaSheet(color), paper, small: small);

  @override
  void paintDayArt(
    Canvas canvas,
    DateTime day,
    LeafSheet sheet,
    Language language,
  ) => paintNightArt(canvas, day, sheet as CryptSheet);

  @override
  IconInks iconsOn(LeafSheet sheet) => sheet.isDark ? icons : parchmentIcons;

  @override
  PartFit fitOf(LeafPart part, Language language) => PartFit(
    size: part != LeafPart.number ? 1 : (language.isArabic ? 1.14 : .98),
  );

  @override
  double get smallPrint => .7;

  @override
  TaskColors task(EventTint tint) => draculaTask(tint);

  @override
  void paintTask(
    Canvas canvas,
    Size size,
    EventTint tint, {
    double done = 0,
    required bool fromRight,
  }) => paintTornTask(canvas, size, tint, done: done, fromRight: fromRight);

  @override
  void paintTint(
    Canvas canvas,
    Rect area,
    EventTint tint, {
    double scale = 1,
    bool quiet = false,
  }) => paintCryptPrint(canvas, area, tint, scale: scale, quiet: quiet);

  @override
  ({Color box, Color tick}) get tick =>
      const (box: Color(0xFF1B1626), tick: Color(0xFFF0475C));

  @override
  Color? get wordEdge => const Color(0xFF17121F);

  @override
  void paintStamp(Canvas canvas, Language language, double press) =>
      paintWaxSeal(canvas, press);

  @override
  World get world => const DraculaWorld();

  @override
  void paintCover(Canvas canvas) => paintDraculaCover(canvas);

  @override
  void paintGuide(
    Canvas canvas,
    double width, {
    double seconds = 0,
    double flying = 0,
  }) => paintBatGuide(canvas, width, seconds, flying);

  @override
  List<String> get guests => const [
    'fangs',
    'pumpkin',
    'bat',
    'rose',
    'potion',
    'ghost',
    'skull',
  ];

  @override
  Color get swatchCover => const Color(0xFF17121F);

  @override
  List<Sticker> get stickers => draculaStickers;

  @override
  List<Washi> get tapes => draculaTapes;

  @override
  List<TextLetters> get hands => const [
    TextLetters.gothic,
    TextLetters.brush,
    TextLetters.serif,
    TextLetters.round,
    TextLetters.poster,
  ];

  @override
  int get penColor => 0xFFEF4A5F;
}
