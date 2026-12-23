import 'package:flutter/material.dart';

import 'package:dayleaf/features/leaf/art/stickers.dart';
import 'package:dayleaf/features/leaf/art/washi.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/looks/look_colors.dart';
import 'package:dayleaf/looks/world.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

/// Everything one calendar is made of. The screens know nothing else about it,
/// so another calendar is one more of these.
abstract class LookKit {
  const LookKit();

  // Around the pages.

  LookColors get colors;
  LookLetters get letters;

  /// For icons on the desk and its buttons.
  IconInks get icons;

  /// The outline of a button. Larger ones have a [size] above 1.
  OutlinedBorder shape([double size = 1]);

  /// The outline of what is picked inside of a [shape].
  OutlinedBorder pickedShape([double size = 1]);

  /// Whether the desk is more than a colour.
  bool get hasDesk => true;

  /// The desk that everything lies on, or the wall that it hangs on. The phone
  /// keeps the [margin] at its lower edge for itself.
  void paintDesk(Canvas canvas, Size size, double margin) {}

  NoteKit get note;

  /// The box that samples of paper lie in.
  void paintTray(Canvas canvas, Size size);

  // The pages, and what holds them.

  /// The cover above a page of [width], as tall as [height].
  void paintBinding(Canvas canvas, double width, double height);

  /// The edge of a page, where it would get lost on the desk.
  Color? get leafEdge => null;

  LeafSheet sheet(LeafColor color);

  /// A name for the words of the app, as sheets have one.
  String nameOf(LeafPaper paper);

  /// The empty page. A [small] one needs no fibres and no print.
  void paintPaper(
    Canvas canvas,
    LeafColor color,
    LeafPaper paper, {
    bool small = false,
  });

  /// The drawing printed on a day. Neighbouring days never share one.
  void paintDayArt(
    Canvas canvas,
    DateTime day,
    LeafSheet sheet,
    Language language,
  );

  /// For icons that are printed on a page.
  IconInks iconsOn(LeafSheet sheet) => icons;

  /// How a printed part differs from the others: letters that are heavy need
  /// less size, and a frame needs room.
  PartFit fitOf(LeafPart part, Language language) => const PartFit();

  /// How much ink there is in the small print of a page.
  double get smallPrint => .62;

  /// The colour a day is printed in, when it is not the ink of the page.
  Color? inkOf(DateTime day, LeafSheet sheet) => null;

  // Tasks.

  TaskColors task(EventTint tint);

  /// The colours of a task on its way to be done.
  TaskColors fade(TaskColors colors, double done) {
    final onLight = colors.paper.computeLuminance() > .3;
    Color to(Color color, double way) =>
        Color.lerp(color, colors.paper, done * way)!;
    return TaskColors(
      colors.paper,
      to(colors.ink, onLight ? .16 : .35),
      to(colors.text, onLight ? .3 : .4),
    );
  }

  /// The strip of a task, with its print. It fades while [done] goes to 1.
  void paintTask(
    Canvas canvas,
    Size size,
    EventTint tint, {
    double done = 0,
    required bool fromRight,
  });

  /// The colour and print of a tint over all of [area]. A [quiet] one stays
  /// behind something else.
  void paintTint(
    Canvas canvas,
    Rect area,
    EventTint tint, {
    double scale = 1,
    bool quiet = false,
  });

  /// The box to tick, and the tick.
  ({Color box, Color tick}) get tick;

  /// Around words that are cut out and stuck on.
  Color? get wordEdge => null;

  /// What a page gets when all of its day is done, about 58 wide around the
  /// middle. [press] goes from 0 to 1 while it comes down.
  void paintStamp(Canvas canvas, Language language, double press);

  // The introduction.

  World get world;

  /// The first sheet of the pad. There has to be room for who shows it around,
  /// above the name.
  void paintCover(Canvas canvas);

  /// Who shows the calendar around, as wide as [width]. It moves with the
  /// [seconds], and more so while it is [flying], from 0 to 1.
  void paintGuide(
    Canvas canvas,
    double width, {
    double seconds = 0,
    double flying = 0,
  });

  /// Stickers for the first page. The introduction brings one, and a finger the
  /// rest.
  List<String> get guests;

  /// The cover of the tiny pads that show the sheets.
  Color get swatchCover => colors.cloth;

  // To decorate pages with.

  List<Sticker> get stickers;
  List<Washi> get tapes;

  /// The hands to write with, the calendar's own first.
  List<TextLetters> get hands => const [
    TextLetters.brush,
    TextLetters.serif,
    TextLetters.round,
    TextLetters.poster,
  ];

  /// What the pen starts with.
  int get penColor => 0xFFD9482B;
}

/// A paper that pages come in.
class LeafSheet {
  const LeafSheet(this.name, this.paper, this.ink);

  /// For the words of the app.
  final String name;
  final Color paper;
  final Color ink;

  bool get isDark => paper.computeLuminance() < .18;

  /// The other side of the paper, which has no print.
  Color get back => Color.lerp(paper, const Color(0xFF6B5B3A), .06)!;
}

/// Where a printed part stands and how large it is, next to what all share.
class PartFit {
  const PartFit({this.size = 1, this.shift = Offset.zero});

  final double size;
  final Offset shift;
}

class TaskColors {
  const TaskColors(this.paper, this.ink, this.text);

  final Color paper;

  /// The print, the time and the place.
  final Color ink;

  /// What the user wrote.
  final Color text;
}

/// Notes are from another block of paper: a dark calendar can have light ones.
class NoteKit {
  const NoteKit({
    required this.colors,
    required this.icons,
    required this.paper,
    required this.rule,
    this.isSquared = false,
    required this.fold,
    required this.below,
    required this.hole,
    required this.choice,
    required this.writingLine,
    required this.hint,
    required this.cards,
    this.cardInk,
    required this.cardEdges,
    required this.arrow,
    required this.stampPaper,
    required this.stampPlace,
    required this.tape,
    required this.slipTape,
    required this.smallTape,
  });

  final LookColors colors;
  final IconInks icons;
  final Color paper;

  /// The print of the paper.
  final Color rule;
  final bool isSquared;

  /// The back of the corner that comes off.
  final Color fold;

  /// The next two pages of a notebook, the lower one first.
  final (Color, Color) below;

  /// Punched for the rings.
  final Color hole;

  /// Behind one of several words.
  final Color choice;

  final Color writingLine;
  final Color hint;

  /// The upper and lower half of a number card, and one that is on edge.
  final (Color, Color, Color) cards;

  /// The number, when it is not in the ink of the paper.
  final Color? cardInk;

  /// The cards below it, the lower one first.
  final (Color, Color) cardEdges;
  final Color arrow;

  final Color stampPaper;

  /// Where a stamp would go.
  final Color stampPlace;

  /// Holds a note.
  final Washi tape;

  /// Holds a message.
  final Washi slipTape;

  /// Holds what lies on a note.
  final Washi smallTape;
}

/// The letters of a calendar.
class LookLetters extends ThemeExtension<LookLetters> {
  const LookLetters({
    required this.title,
    required this.hand,
    required this.plain,
  });

  /// Printed on pages and used for titles.
  final Lettering title;

  /// What the user writes.
  final Lettering hand;

  /// Buttons and small text.
  final Lettering plain;

  @override
  LookLetters copyWith() => this;

  @override
  LookLetters lerp(LookLetters? other, double t) => t < .5 ? this : other!;
}
