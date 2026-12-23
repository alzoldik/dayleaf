import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

/// A small stack of paper cards with a number. Pulling up, or tapping the upper
/// half, flips to a later one; down goes back.
class FlipCard extends StatefulWidget {
  const FlipCard({
    super.key,
    required this.text,
    required this.label,
    required this.onStep,
  });

  static const size = Size(52, 92);

  final String text;

  /// What the number is, for a screen reader.
  final String label;

  /// 1 for later and -1 for earlier.
  final ValueChanged<int> onStep;

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard>
    with SingleTickerProviderStateMixin {
  late final _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
    value: 1,
  );
  late String _before = widget.text;
  int _way = 1;
  double _dragged = 0;

  @override
  void didUpdateWidget(FlipCard old) {
    super.didUpdateWidget(old);
    if (old.text == widget.text) return;
    _before = old.text;
    MediaQuery.disableAnimationsOf(context)
        ? _flip.value = 1
        : _flip.forward(from: 0);
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  void _step(int way) {
    _way = way;
    HapticFeedback.selectionClick();
    widget.onStep(way);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: widget.label,
    value: widget.text,
    increasedValue: context.words.later,
    decreasedValue: context.words.earlier,
    onIncrease: () => _step(1),
    onDecrease: () => _step(-1),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapUp: (details) =>
          _step(details.localPosition.dy < FlipCard.size.height / 2 ? 1 : -1),
      onVerticalDragStart: (_) => _dragged = 0,
      onVerticalDragUpdate: (details) {
        _dragged += details.delta.dy;
        while (_dragged.abs() >= 17) {
          final way = _dragged < 0 ? 1 : -1;
          _dragged += way * 17;
          _step(way);
        }
      },
      child: CustomPaint(
        size: FlipCard.size,
        painter: _CardPainter(this, widget.text, context.language),
      ),
    ),
  );
}

class _CardPainter extends CustomPainter {
  _CardPainter(this.card, this.text, this.language)
    : super(repaint: card._flip);

  final _FlipCardState card;
  final String text;
  final Language language;

  static const _top = 17.0;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Rect.fromLTRB(0, _top, size.width, size.height - _top);
    _arrow(canvas, Offset(size.width / 2, 7), -1);
    _arrow(canvas, Offset(size.width / 2, size.height - 7), 1);

    RRect sheet(double shift, double inset) => RRect.fromRectAndRadius(
      Rect.fromLTRB(
        area.left + inset,
        area.top,
        area.right - inset,
        area.bottom + shift,
      ),
      const Radius.circular(9),
    );
    canvas
      ..drawRRect(
        sheet(4, 1).shift(const Offset(0, 3)),
        Paint()
          ..color = const Color(0x2E1D2A24)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      )
      ..drawRRect(sheet(4.5, 3), Paint()..color = const Color(0xFFDDD8C6))
      ..drawRRect(sheet(2.2, 1.4), Paint()..color = const Color(0xFFEDE8D8));

    final t = Curves.easeInOut.transform(card._flip.value);
    final before = card._before;
    final up = card._way > 0;
    if (t >= 1) {
      _half(canvas, area, text, top: true);
      _half(canvas, area, text, top: false);
    } else {
      // The half that turns away uncovers the new number behind it.
      _half(canvas, area, up ? before : text, top: true);
      _half(canvas, area, up ? text : before, top: false);
      final first = t < .5;
      final open = first ? cos(t * pi) : -cos(t * pi);
      _half(
        canvas,
        area,
        first ? before : text,
        top: first ? !up : up,
        open: max(open, .001),
      );
    }
    final middle = area.center.dy;
    canvas.drawLine(
      Offset(area.left, middle),
      Offset(area.right, middle),
      Paint()
        ..color = const Color(0x2B1D2A24)
        ..strokeWidth = 1,
    );
    for (final x in [area.left + 1, area.right - 1]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, middle), width: 5, height: 11),
          const Radius.circular(2.5),
        ),
        Paint()..color = AppColors.cloth,
      );
    }
  }

  /// One half of a card, folded towards the middle as [open] goes to 0.
  void _half(
    Canvas canvas,
    Rect area,
    String text, {
    required bool top,
    double open = 1,
  }) {
    final middle = area.center.dy;
    canvas
      ..save()
      ..translate(0, middle)
      ..scale(1, open)
      ..translate(0, -middle)
      ..clipRect(
        top
            ? Rect.fromLTRB(area.left, area.top, area.right, middle)
            : Rect.fromLTRB(area.left, middle, area.right, area.bottom),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(area, const Radius.circular(9)),
        Paint()
          ..color = Color.lerp(
            const Color(0xFFE2DCC8),
            top ? const Color(0xFFFFFEF9) : const Color(0xFFFBF8EE),
            open,
          )!,
      );
    final number = leafText(
      text,
      Lettering.title.style(
        language,
        39,
        height: 1,
        spacing: -.6,
        color: AppColors.ink,
      ),
      language: language,
    );
    number.paint(
      canvas,
      Offset(area.center.dx - number.width / 2, middle - number.height / 2 - 1),
    );
    canvas.restore();
  }

  void _arrow(Canvas canvas, Offset at, double way) => canvas.drawPath(
    Path()
      ..moveTo(at.dx - 6, at.dy - 3 * way)
      ..lineTo(at.dx, at.dy + 3 * way)
      ..lineTo(at.dx + 6, at.dy - 3 * way),
    Paint()
      ..color = const Color(0xFF8B978D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );

  @override
  bool shouldRepaint(_CardPainter old) =>
      old.text != text || old.language != language;
}
