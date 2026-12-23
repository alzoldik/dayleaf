import 'package:flutter/material.dart';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/features/leaf/art/washi.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/looks/look_colors.dart';
import 'package:dayleaf/looks/look_kit.dart';
import 'package:dayleaf/looks/workshop/binding.dart';
import 'package:dayleaf/looks/workshop/cover.dart';
import 'package:dayleaf/looks/workshop/day_art.dart';
import 'package:dayleaf/looks/workshop/desk.dart';
import 'package:dayleaf/looks/workshop/guide.dart';
import 'package:dayleaf/looks/workshop/icons.dart';
import 'package:dayleaf/looks/workshop/paper.dart';
import 'package:dayleaf/looks/workshop/stamp.dart';
import 'package:dayleaf/looks/workshop/stickers.dart';
import 'package:dayleaf/looks/workshop/tapes.dart';
import 'package:dayleaf/looks/workshop/tasks.dart';
import 'package:dayleaf/looks/workshop/tray.dart';
import 'package:dayleaf/looks/workshop/world.dart';
import 'package:dayleaf/looks/world.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

const _chalk = Color(0xFFF1EEE6);
const _black = Color(0xFF1E2327);

const _colors = LookColors(
  desk: Color(0xFF2A2E32),
  card: Color(0xFF3D444A),
  ink: _chalk,
  soft: Color(0xFFB9BFC1),
  line: Color(0xFF565D63),
  cloth: Color(0xFFE8641C),
  onCloth: _black,
  accent: Color(0xFFFF8A45),
  picked: Color(0xFFE8641C),
  onPicked: _black,
  chosen: Color(0xFF6B3A1E),
  faint: Color(0xFF596168),
  action: Color(0xFFF0701E),
  onAction: _black,
  shadow: Color(0xFF0C0E10),
);

/// Plans, leather and steel. Nothing smiles here.
class WorkshopKit extends LookKit {
  const WorkshopKit();

  @override
  LookColors get colors => _colors;

  @override
  LookLetters get letters => const LookLetters(
    title: Lettering.heavy,
    hand: Lettering.marker,
    plain: Lettering.steel,
  );

  @override
  IconInks get icons => workshopIcons;

  @override
  OutlinedBorder shape([double size = 1]) => RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(11 * size),
    side: const BorderSide(color: Color(0xFF596168), width: 1.2),
  );

  @override
  OutlinedBorder pickedShape([double size = 1]) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(8 * size));

  @override
  void paintDesk(Canvas canvas, Size size, double margin) =>
      paintSteelFloor(canvas, size);

  @override
  NoteKit get note => const NoteKit(
    colors: LookColors(
      desk: Color(0xFFE4E5DE),
      card: Color(0xFFF3F3EE),
      ink: Color(0xFF22282D),
      soft: Color(0xFF59646B),
      line: Color(0xFFC3C9C8),
      cloth: Color(0xFFE8641C),
      onCloth: _black,
      accent: Color(0xFFB8440A),
      picked: Color(0xFFF7CDB0),
      onPicked: Color(0xFF22282D),
      chosen: Color(0xFFF7CDB0),
      faint: Color(0xFFC3C9C8),
      action: Color(0xFFF0701E),
      onAction: _black,
      shadow: Color(0xFF0C0E10),
    ),
    icons: planIcons,
    paper: Color(0xFFE4E5DE),
    rule: Color(0x334A7396),
    isSquared: true,
    fold: Color(0xFFC4C9C5),
    below: (Color(0xFFB9BEBA), Color(0xFFCED2CD)),
    hole: Color(0xFF23272B),
    choice: Color(0xFFD3DADA),
    writingLine: Color(0xFF9FB0BA),
    hint: Color(0xFF6D7A81),
    cards: (Color(0xFF3A434A), Color(0xFF2C3339), Color(0xFF59646B)),
    cardInk: _chalk,
    cardEdges: (Color(0xFF1A1F23), Color(0xFF23292E)),
    arrow: Color(0xFF7C8A92),
    stampPaper: Color(0xFFF7F6F1),
    stampPlace: Color(0xFF7C8A92),
    tape: hazard,
    slipTape: strap,
    smallTape: ruler,
  );

  @override
  void paintTray(Canvas canvas, Size size) => paintToolDrawer(canvas, size);

  @override
  void paintBinding(Canvas canvas, double width, double height) =>
      paintBoltedLeather(canvas, width, height);

  @override
  LeafSheet sheet(LeafColor color) => workshopSheet(color);

  @override
  String nameOf(LeafPaper paper) => workshopPaperName(paper);

  @override
  void paintPaper(
    Canvas canvas,
    LeafColor color,
    LeafPaper paper, {
    bool small = false,
  }) => paintPlanPaper(canvas, workshopSheet(color), paper, small: small);

  @override
  void paintDayArt(
    Canvas canvas,
    DateTime day,
    LeafSheet sheet,
    Language language,
  ) => paintPlanArt(canvas, day, sheet as PlanSheet);

  @override
  IconInks iconsOn(LeafSheet sheet) => sheet.isDark ? icons : planIcons;

  @override
  PartFit fitOf(LeafPart part, Language language) =>
      PartFit(size: part == LeafPart.number ? .8 : .88);

  @override
  double get smallPrint => .78;

  @override
  TaskColors task(EventTint tint) => workshopTask(tint);

  @override
  void paintTask(
    Canvas canvas,
    Size size,
    EventTint tint, {
    double done = 0,
    required bool fromRight,
  }) => paintPlateTask(canvas, size, tint, done: done, fromRight: fromRight);

  @override
  void paintTint(
    Canvas canvas,
    Rect area,
    EventTint tint, {
    double scale = 1,
    bool quiet = false,
  }) => paintWorkshopPrint(canvas, area, tint, scale: scale, quiet: quiet);

  @override
  ({Color box, Color tick}) get tick =>
      const (box: Color(0xFF262C31), tick: Color(0xFFFF7A2F));

  @override
  void paintStamp(Canvas canvas, Language language, double press) =>
      paintDoneRubber(canvas, language, press);

  @override
  World get world => const WorkshopWorld();

  @override
  void paintCover(Canvas canvas) => paintWorkshopCover(canvas);

  @override
  void paintGuide(
    Canvas canvas,
    double width, {
    double seconds = 0,
    double flying = 0,
  }) => paintPaperPlane(canvas, width, seconds, flying);

  @override
  List<String> get guests => const [
    'helmet',
    'motorbike',
    'trophy',
    'gamepad',
    'flame',
    'football',
    'gear',
  ];

  @override
  Color get swatchCover => const Color(0xFF6E4021);

  @override
  List<Sticker> get stickers => workshopStickers;

  @override
  List<Washi> get tapes => workshopTapes;

  @override
  List<TextLetters> get hands => const [
    TextLetters.heavy,
    TextLetters.brush,
    TextLetters.serif,
    TextLetters.round,
    TextLetters.poster,
  ];

  @override
  int get penColor => 0xFFE05A14;
}
