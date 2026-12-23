import 'dart:math';

import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/leaf/presentation/look_shelf.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';
import 'package:dayleaf/features/tear/presentation/pad_parts.dart';
import 'package:dayleaf/features/tear/presentation/riffle_pad.dart';
import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/shared/date_words.dart';
import 'package:dayleaf/shared/dates.dart';
import 'package:dayleaf/shared/language.dart';

/// The user's own page in one of the calendars, and all of them on hooks below.
/// When another one is chosen the pages blow over, and come to rest in it.
class LookStep extends StatefulWidget {
  const LookStep({
    super.key,
    required this.model,
    required this.day,
    required this.style,
    required this.onChanged,
  });

  final JournalModel model;
  final DateTime day;
  final LeafStyle style;
  final ValueChanged<Look> onChanged;

  @override
  State<LookStep> createState() => _LookStepState();
}

class _LookStepState extends State<LookStep>
    with SingleTickerProviderStateMixin {
  late final _wind = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
    value: 1,
  );
  late Look _before = widget.style.look;
  late List<PadPage> _pages = [_pageOf(widget.day, widget.style)];

  PadPage _pageOf(DateTime day, LeafStyle style) => (
    paint: (canvas) =>
        paintLeaf(canvas, day, style, widget.model.piecesOn(day)),
    back: style.sheet.back,
  );

  @override
  void didUpdateWidget(LookStep old) {
    super.didUpdateWidget(old);
    final LookStep(:day, :style) = widget;
    final before = old.style;
    if (before.look == style.look && before.language == style.language) return;
    _before = before.look;
    final isStill = MediaQuery.disableAnimationsOf(context);
    if (before.look == style.look || isStill) {
      _pages = [_pageOf(day, style)];
      _wind.value = 1;
      return;
    }
    _pages = [
      for (final way in [0, 1, 2]) _pageOf(addDays(day, way), before),
      for (final way in [-2, -1, 0]) _pageOf(addDays(day, way), style),
    ];
    _wind.forward(from: 0);
  }

  @override
  void dispose() {
    _wind.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final BoxConstraints(maxWidth: width, maxHeight: height) = constraints;
      final isWide = width > height * 1.4;
      final shelfWidth = min(isWide ? width - height : width - 28, 540.0);
      final size = min(shelfWidth / 4 - 12, height * (isWide ? .4 : .19));
      const ratio = 340 / (316 + bindingHeight + 14);
      final padWidth = isWide
          ? min(width * .45, (height - 12) * ratio)
          : min(
              min(width - 56, 520.0),
              (height - LookShelf.heightOf(size, isHung: true) - 34) * ratio,
            );
      final pad = Semantics(
        image: true,
        label: context.language.longDay(widget.day),
        child: SizedBox(
          width: padWidth,
          child: RifflePad(
            pages: _pages,
            leafSize: leafSize,
            look: widget.style.look,
            before: _before,
            wind: _wind,
          ),
        ),
      );
      final shelf = SizedBox(
        width: shelfWidth,
        child: LookShelf(
          style: widget.style,
          day: widget.day,
          size: size,
          ink: context.colors.ink,
          isHung: true,
          onChanged: widget.onChanged,
        ),
      );
      return isWide
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [pad, shelf],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [pad, shelf],
            );
    },
  );
}
