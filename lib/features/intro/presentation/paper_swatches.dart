import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';

/// The colours of paper as tiny pads.
class PaperSwatches extends StatelessWidget {
  const PaperSwatches({
    super.key,
    required this.color,
    required this.onChanged,
  });

  final LeafColor color;
  final ValueChanged<LeafColor> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final option in LeafColor.values)
        Expanded(
          child: Semantics(
            button: true,
            selected: option == color,
            label: context.words.paperNamed(
              context.words.colorName(option.name),
            ),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: option == color
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onChanged(option);
                    },
              child: TweenAnimationBuilder(
                tween: Tween(end: option == color ? 1.0 : 0.0),
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutBack,
                builder: (context, lift, _) => CustomPaint(
                  size: const Size(double.infinity, 56),
                  painter: _SwatchPainter(option, lift),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _SwatchPainter extends CustomPainter {
  const _SwatchPainter(this.color, this.lift);

  final LeafColor color;
  final double lift;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..translate(size.width / 2, size.height / 2 - 3 * lift)
      ..rotate(-.08 * lift)
      ..scale(.94 + .16 * lift);
    const page = Rect.fromLTRB(-17, -16, 17, 18);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          page.shift(Offset(0, 2 + 3 * lift)),
          const Radius.circular(5),
        ),
        Paint()
          ..color = const Color(0x520A1512)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 + 2.5 * lift),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(page, const Radius.circular(4)),
        Paint()..color = Color(color.value),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(page, const Radius.circular(4)),
        Paint()
          ..color = const Color(0x66F1EEDF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTRB(-18.5, -21, 18.5, -14),
          const Radius.circular(2.5),
        ),
        Paint()..color = const Color(0xFF7FB08F),
      );
    if (lift > .05) {
      canvas
        ..translate(14, 14)
        ..scale(lift.clamp(0, 1));
      CuteIcon.check.paint(canvas, 20);
    }
  }

  @override
  bool shouldRepaint(_SwatchPainter old) => old.lift != lift;
}
