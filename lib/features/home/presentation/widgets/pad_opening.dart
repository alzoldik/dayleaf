import 'package:flutter/material.dart';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';
import 'package:dayleaf/features/tear/logic/pad_drop.dart';
import 'package:dayleaf/features/tear/presentation/riffle_pad.dart';
import 'package:dayleaf/shared/dates.dart';

/// The app's first moment: the pad drops in and the last days blow over until
/// today is on top, just where the day view has it.
class PadOpening extends StatefulWidget {
  const PadOpening({
    super.key,
    required this.model,
    required this.today,
    required this.pad,
    required this.time,
  });

  static const duration = Duration(milliseconds: 1550);

  final JournalModel model;
  final DateTime today;
  final Rect pad;
  final Animation<double> time;

  @override
  State<PadOpening> createState() => _PadOpeningState();
}

class _PadOpeningState extends State<PadOpening> {
  static const _days = 8;

  late final _drop = CurvedAnimation(
    parent: widget.time,
    curve: const Interval(0, .34),
  );
  late final _wind = CurvedAnimation(
    parent: widget.time,
    curve: const Interval(.24, 1),
  );
  late final List<PaintPage> _pages = [
    for (var i = _days; i >= 0; i--)
      (canvas) {
        final day = addDays(widget.today, -i);
        paintLeaf(canvas, day, widget.model.style, widget.model.piecesOn(day));
      },
  ];

  @override
  void dispose() {
    _drop.dispose();
    _wind.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _drop,
    builder: (context, child) {
      final (:above, :squash) = dropAt(_drop.value);
      return Transform.translate(
        offset: Offset(0, -above * (widget.pad.bottom + 60)),
        child: Transform.rotate(
          angle: -.09 * above,
          child: Transform.scale(
            scaleX: 1 + squash * .5,
            scaleY: 1 - squash,
            alignment: Alignment.bottomCenter,
            child: child,
          ),
        ),
      );
    },
    child: RifflePad(
      pages: _pages,
      leafSize: leafSize,
      back: Color.lerp(
        Color(widget.model.style.color.value),
        const Color(0xFF6B5B3A),
        .06,
      )!,
      wind: _wind,
    ),
  );
}
