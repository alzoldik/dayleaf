import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/decorate/presentation/widgets/color_note.dart';
import 'package:dayleaf/shared/language.dart';

/// Inks that look right on the papers of the pages.
const pieceColors = [
  (0xFF1D2A24, 'ink'),
  (0xFFD9482B, 'red'),
  (0xFFE98A2E, 'orange'),
  (0xFFF2C230, 'yellow'),
  (0xFF5C8A4E, 'green'),
  (0xFFA9D29A, 'mint'),
  (0xFF2E8C86, 'teal'),
  (0xFF4F86B8, 'blue'),
  (0xFFA5D0EC, 'sky'),
  (0xFF2A4470, 'navy'),
  (0xFF7A55A8, 'purple'),
  (0xFFCDB8EA, 'lilac'),
  (0xFFE07A8B, 'pink'),
  (0xFFF7C5CC, 'blush'),
  (0xFF8A5A3A, 'brown'),
  (0xFFFFFFFF, 'white'),
];

/// Colours to scroll through, after a wheel with all the others.
class ColorRow extends StatelessWidget {
  const ColorRow({super.key, required this.selected, required this.onChanged});

  final int? selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final own =
        selected != null && pieceColors.every((color) => color.$1 != selected);
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _dot(
            context,
            label: context.words.anyColour,
            isOn: own,
            fill: own ? Color(selected!) : null,
            onTap: () async {
              final color = await pickAnyColor(context, selected ?? 0xFFD9482B);
              if (color != null) onChanged(color);
            },
          ),
          for (final (color, name) in pieceColors)
            _dot(
              context,
              label: context.words.inkName(name),
              isOn: color == selected,
              fill: Color(color),
              onTap: () {
                HapticFeedback.selectionClick();
                onChanged(color);
              },
            ),
        ],
      ),
    );
  }

  Widget _dot(
    BuildContext context, {
    required String label,
    required bool isOn,
    required Color? fill,
    required VoidCallback onTap,
  }) => Semantics(
    button: true,
    selected: isOn,
    label: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 42,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: isOn ? 34 : 28,
            height: isOn ? 34 : 28,
            decoration: BoxDecoration(
              color: fill,
              gradient: fill == null
                  ? const SweepGradient(colors: rainbow)
                  : null,
              shape: BoxShape.circle,
              border: Border.all(color: context.colors.card, width: 3),
              boxShadow: [
                BoxShadow(
                  color: isOn ? context.colors.ink : context.colors.line,
                  spreadRadius: isOn ? 2 : 1,
                ),
              ],
            ),
            child: isOn && fill != null && label == context.words.anyColour
                ? const CustomPaint(painter: _RainbowRing())
                : null,
          ),
        ),
      ),
    ),
  );
}

/// Shows that the wheel still has more, around the colour taken from it.
class _RainbowRing extends CustomPainter {
  const _RainbowRing();

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.drawCircle(
      area.center,
      min(size.width, size.height) / 2 - 2,
      Paint()
        ..shader = const SweepGradient(colors: rainbow).createShader(area)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(_RainbowRing old) => false;
}
