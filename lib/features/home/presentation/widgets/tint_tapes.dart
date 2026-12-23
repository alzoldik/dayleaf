import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/leaf/art/tint_prints.dart';
import 'package:dayleaf/features/leaf/art/washi.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';

/// The colours of an event as short pieces of tape. The chosen one comes loose.
class TintTapes extends StatelessWidget {
  const TintTapes({super.key, required this.tint, required this.onChanged});

  final EventTint tint;
  final ValueChanged<EventTint> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final option in EventTint.values)
        Expanded(
          child: Semantics(
            button: true,
            selected: option == tint,
            label: context.words.tintName(option.name),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                onChanged(option);
              },
              child: TweenAnimationBuilder(
                tween: Tween(end: option == tint ? 1.0 : 0.0),
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutBack,
                builder: (context, lift, _) => CustomPaint(
                  size: const Size(double.infinity, 48),
                  painter: _TapePainter(option, lift),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _TapePainter extends CustomPainter {
  const _TapePainter(this.tint, this.lift);

  final EventTint tint;
  final double lift;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = eventColors(tint);
    final length = min(size.width - 9, 74.0);
    final up = lift.clamp(0.0, 1.0);
    canvas
      ..save()
      ..translate(size.width / 2, size.height / 2 - 2 * lift)
      ..rotate(-.1 * lift)
      ..scale(1 + .08 * lift);
    paintStrip(canvas, length, lift: up * .5, (from, to) {
      canvas.drawRect(
        Rect.fromLTRB(from, -tapeHeight / 2, to, tapeHeight / 2),
        Paint()..color = Color.lerp(colors.paper, colors.ink, .1)!,
      );
      final (:path, :pen) = tintPrint(
        tint,
        Rect.fromLTRB(from, -tapeHeight / 2, to, tapeHeight / 2),
      );
      canvas.drawPath(
        path,
        printPaint(pen)..color = colors.ink.withValues(alpha: .5),
      );
    });
    canvas.restore();
    if (up > 0) {
      canvas
        ..translate(size.width / 2 + length / 2 - 7, size.height / 2 - 13)
        ..scale(up);
      CuteIcon.check.paint(canvas, 21);
    }
  }

  @override
  bool shouldRepaint(_TapePainter old) => old.lift != lift || old.tint != tint;
}
