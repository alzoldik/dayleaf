import 'package:flutter/material.dart';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/features/leaf/art/washi.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/looks/garden/binding.dart';
import 'package:dayleaf/looks/garden/cover.dart';
import 'package:dayleaf/looks/garden/day_art.dart';
import 'package:dayleaf/looks/garden/icons.dart';
import 'package:dayleaf/looks/garden/paper.dart';
import 'package:dayleaf/looks/garden/prints.dart';
import 'package:dayleaf/looks/garden/stamp.dart';
import 'package:dayleaf/looks/garden/stickers.dart';
import 'package:dayleaf/looks/garden/tapes.dart';
import 'package:dayleaf/looks/garden/tasks.dart';
import 'package:dayleaf/looks/garden/tray.dart';
import 'package:dayleaf/looks/garden/world.dart';
import 'package:dayleaf/looks/look_colors.dart';
import 'package:dayleaf/looks/look_kit.dart';
import 'package:dayleaf/looks/world.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

const _colors = LookColors(
  desk: Color(0xFFE9EDE5),
  card: Color(0xFFFBFCF9),
  ink: Color(0xFF1D2A24),
  soft: Color(0xFF5F6D65),
  line: Color(0xFFD3DACE),
  cloth: Color(0xFF2F5D4A),
  onCloth: Color(0xFFFBFCF9),
  accent: Color(0xFFC9431F),
  picked: Color(0xFFE9EDE5),
  onPicked: Color(0xFF1D2A24),
  chosen: Color(0xFFD5E5CC),
  faint: Color(0xFFC6CFC1),
  action: Color(0xFF1D2A24),
  onAction: Color(0xFFFBFCF9),
  shadow: Color(0xFF1D2A24),
);

/// Green cloth, leaves and flowers: the first calendar.
class GardenKit extends LookKit {
  const GardenKit();

  @override
  LookColors get colors => _colors;

  @override
  LookLetters get letters => const LookLetters(
    title: Lettering.serif,
    hand: Lettering.brush,
    plain: Lettering.round,
  );

  @override
  IconInks get icons => gardenIcons;

  @override
  OutlinedBorder shape([double size = 1]) => const StadiumBorder();

  @override
  OutlinedBorder pickedShape([double size = 1]) => const StadiumBorder();

  @override
  bool get hasDesk => false;

  @override
  NoteKit get note => const NoteKit(
    colors: _colors,
    icons: gardenIcons,
    paper: Color(0xFFFCF9F0),
    rule: Color(0x141D2A24),
    fold: Color(0xFFE7DFC9),
    below: (Color(0xFFDCD6C2), Color(0xFFEBE6D6)),
    hole: Color(0xFF4A574F),
    choice: Color(0xFFEDE7D4),
    writingLine: Color(0xFFC9CFC0),
    hint: Color(0xFF7D897F),
    cards: (Color(0xFFFFFEF9), Color(0xFFFBF8EE), Color(0xFFE2DCC8)),
    cardEdges: (Color(0xFFDDD8C6), Color(0xFFEDE8D8)),
    arrow: Color(0xFF8B978D),
    stampPaper: Color(0xFFFBEDE4),
    stampPlace: Color(0xFF9DA99F),
    tape: gingham,
    slipTape: citrus,
    smallTape: dots,
  );

  @override
  void paintTray(Canvas canvas, Size size) => paintWoodTray(canvas, size);

  @override
  void paintBinding(Canvas canvas, double width, double height) =>
      paintCloth(canvas, width, height);

  @override
  LeafSheet sheet(LeafColor color) => gardenSheet(color);

  @override
  String nameOf(LeafPaper paper) => paper.name;

  @override
  void paintPaper(
    Canvas canvas,
    LeafColor color,
    LeafPaper paper, {
    bool small = false,
  }) => paintSoftPaper(canvas, gardenSheet(color), paper, small: small);

  @override
  void paintDayArt(
    Canvas canvas,
    DateTime day,
    LeafSheet sheet,
    Language language,
  ) => paintBrushArt(canvas, day, ink: sheet.ink);

  @override
  TaskColors task(EventTint tint) => gardenTask(tint);

  @override
  TaskColors fade(TaskColors colors, double done) => TaskColors(
    colors.paper,
    Color.lerp(colors.ink, _colors.soft, done * .6)!,
    Color.lerp(colors.text, _colors.soft, done)!,
  );

  @override
  void paintTask(
    Canvas canvas,
    Size size,
    EventTint tint, {
    double done = 0,
    required bool fromRight,
  }) => paintTapeTask(canvas, size, tint, done: done, fromRight: fromRight);

  @override
  void paintTint(
    Canvas canvas,
    Rect area,
    EventTint tint, {
    double scale = 1,
    bool quiet = false,
  }) => paintTintPrint(canvas, area, tint, scale: scale, quiet: quiet);

  @override
  ({Color box, Color tick}) get tick =>
      const (box: Color(0xF2FFFFFF), tick: Color(0xFFD9482B));

  @override
  Color? get wordEdge => const Color(0xFFFFFFFF);

  @override
  void paintStamp(Canvas canvas, Language language, double press) =>
      paintLeafStamp(canvas, press);

  @override
  World get world => const GardenWorld();

  @override
  void paintCover(Canvas canvas) => paintGardenCover(canvas);

  @override
  void paintGuide(
    Canvas canvas,
    double width, {
    double seconds = 0,
    double flying = 0,
  }) => CuteIcon.leaf.paint(canvas, width, gardenIcons);

  @override
  List<String> get guests => const [
    'strawberry',
    'flower',
    'heart',
    'star',
    'cloud',
    'sun',
    'cake',
  ];

  @override
  Color get swatchCover => const Color(0xFF7FB08F);

  @override
  List<Sticker> get stickers => gardenStickers;

  @override
  List<Washi> get tapes => gardenTapes;
}
