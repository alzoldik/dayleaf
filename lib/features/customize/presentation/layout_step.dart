import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/leaf/presentation/still_pad.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/round_button.dart';

/// Moves, hides and rewrites the printed parts of a page.
class LayoutStep extends StatefulWidget {
  const LayoutStep({
    super.key,
    required this.day,
    required this.style,
    required this.onChanged,
  });

  final DateTime day;
  final LeafStyle style;
  final ValueChanged<LeafStyle> onChanged;

  @override
  State<LayoutStep> createState() => _LayoutStepState();
}

class _LayoutStepState extends State<LayoutStep> {
  LeafPart? _selected;

  /// The part's place while a finger moves it.
  PartStyle? _held;

  LeafStyle get _style => switch ((_selected, _held)) {
    (final LeafPart part, final PartStyle held) => widget.style.withPart(
      part,
      held,
    ),
    _ => widget.style,
  };

  LeafPart? _hit(Offset point) {
    // The drawing covers most of the page, so it is the last to be picked.
    for (final part in LeafPart.values) {
      final style = _style[part];
      if (style.visible &&
          partBounds(part, _style, widget.day).inflate(4).contains(point)) {
        return part;
      }
    }
    return null;
  }

  void _move(Offset delta) {
    final part = _selected;
    if (part == null) return;
    final now = _held ?? widget.style[part];
    if (!now.visible) return;
    var to = now.center + delta;
    to = Offset(
      to.dx.clamp(20.0, leafSize.width - 20),
      to.dy.clamp(20.0, leafSize.height - 14),
    );
    setState(() => _held = now.copyWith(center: to));
  }

  void _drop() {
    final part = _selected;
    var held = _held;
    if (part == null || held == null) return;
    // Settles on the middle line when it is close.
    final middle = leafSize.width / 2;
    if ((held.center.dx - middle).abs() < 6) {
      held = held.copyWith(center: Offset(middle, held.center.dy));
      HapticFeedback.selectionClick();
    }
    _held = null;
    widget.onChanged(widget.style.withPart(part, held));
  }

  void _tapChip(LeafPart part) {
    final style = widget.style[part];
    if (!style.visible) {
      widget.onChanged(
        widget.style.withPart(part, style.copyWith(visible: true)),
      );
    }
    setState(
      () => _selected = _selected == part && style.visible ? null : part,
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth > constraints.maxHeight * 1.4;
      final width = wide
          ? min(constraints.maxWidth * .45, constraints.maxHeight - 30)
          : min(
              min(constraints.maxWidth - 36, 460.0),
              (constraints.maxHeight - 160) / 316 * 340,
            );
      final page = SizedBox(
        width: width,
        height: width / leafSize.aspectRatio,
        child: _page(width / leafSize.width),
      );
      final chips = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: _chips(),
      );
      return Center(
        child: wide
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  page,
                  Flexible(child: chips),
                ],
              )
            : Column(
                children: [
                  const SizedBox(height: 10),
                  page,
                  const SizedBox(height: 26),
                  Expanded(child: SingleChildScrollView(child: chips)),
                ],
              ),
      );
    },
  );

  Widget _page(double scale) {
    final part = _selected;
    final style = _style;
    final shown = part != null && style[part].visible && _held == null;
    final bounds = part == null
        ? Rect.zero
        : partBounds(part, style, widget.day);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTapUp: (details) =>
                setState(() => _selected = _hit(details.localPosition / scale)),
            onPanDown: (details) {
              final hit = _hit(details.localPosition / scale);
              // A part that is already picked wins over what lies on top of it.
              final keeps =
                  part != null &&
                  style[part].visible &&
                  bounds.inflate(4).contains(details.localPosition / scale);
              if (!keeps && hit != null) setState(() => _selected = hit);
            },
            onPanUpdate: (details) => _move(details.delta / scale),
            onPanEnd: (_) => _drop(),
            onPanCancel: _drop,
            child: CustomPaint(
              painter: StillPadPainter(
                look: style.look,
                version: (style, part),
                paintPage: (canvas) {
                  paintLeaf(canvas, widget.day, style, const []);
                  if (part != null && style[part].visible) {
                    canvas.drawRRect(
                      RRect.fromRectAndRadius(
                        bounds.inflate(3),
                        const Radius.circular(8),
                      ),
                      Paint()
                        ..color = style.kit.colors.accent
                        ..style = PaintingStyle.stroke
                        ..strokeWidth = 1.4,
                    );
                  }
                },
              ),
            ),
          ),
        ),
        if (shown)
          Positioned(
            left: (bounds.center.dx * scale - 46).clamp(
              0.0,
              leafSize.width * scale - 92,
            ),
            top: bounds.top < 60
                ? bounds.bottom * scale + 8
                : bounds.top * scale - 54,
            child: ButtonPill(
              children: [
                if (part.variants > 1)
                  RoundButton(
                    icon: CuteIcon.swap,
                    label: context.words.writeOtherWay,
                    onPressed: () => widget.onChanged(
                      widget.style.withPart(
                        part,
                        style[part].copyWith(
                          variant: (style[part].variant + 1) % part.variants,
                        ),
                      ),
                    ),
                  ),
                RoundButton(
                  icon: CuteIcon.hide,
                  label: context.words.hide,
                  onPressed: () => widget.onChanged(
                    widget.style.withPart(
                      part,
                      style[part].copyWith(visible: false),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _chips() => Wrap(
    alignment: WrapAlignment.center,
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final part in LeafPart.values)
        FilterChip(
          label: Text(context.words.partName(part.name)),
          selected: widget.style[part].visible,
          onSelected: (_) => _tapChip(part),
          showCheckmark: false,
          avatar: CuteIconView(
            widget.style[part].visible ? CuteIcon.show : CuteIcon.hide,
            size: 20,
          ),
          backgroundColor: const Color(0x00FFFFFF),
          selectedColor: context.colors.card,
          side: BorderSide(
            color: _selected == part
                ? context.colors.accent
                : context.colors.line,
            width: _selected == part ? 1.6 : 1,
          ),
          shape: context.kit.pickedShape(),
        ),
      ActionChip(
        label: Text(context.words.startOver),
        onPressed: () {
          setState(() => _selected = null);
          widget.onChanged(widget.style.withDefaultParts());
        },
        backgroundColor: const Color(0x00FFFFFF),
        side: BorderSide.none,
        shape: context.kit.pickedShape(),
      ),
    ],
  );
}
