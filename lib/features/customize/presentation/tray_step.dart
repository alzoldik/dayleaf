import 'dart:math';

import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/tear/presentation/tear_pad.dart';
import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/looks/looks.dart';
import 'package:dayleaf/shared/language.dart';

/// A tray with a pad of samples. Tearing one off shows the next.
class TrayStep extends StatelessWidget {
  const TrayStep({
    super.key,
    required this.look,
    required this.name,
    required this.count,
    required this.index,
    required this.labelOf,
    required this.styleOf,
    required this.version,
    required this.onChanged,
  });

  final Look look;
  final String name;
  final int count;
  final int index;
  final String Function(int index) labelOf;
  final LeafChoice Function(int index) styleOf;
  final Object version;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = min(
        min(constraints.maxWidth - 32, 440.0),
        (constraints.maxHeight - 50) / 1.02,
      );
      final padWidth = width * .68;
      final colors = context.colors;
      final light = colors.isDark ? colors.ink : colors.card;
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: width,
              height: width * 1.02,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _TrayPainter(look)),
                  ),
                  Positioned(
                    right: width * .075,
                    top: 0,
                    bottom: width * .1,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < count; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: i == index ? 8 : 5,
                            height: i == index ? 8 : 5,
                            margin: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: light.withAlpha(i == index ? 0xFF : 0x66),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: (width - padWidth) / 2,
                    top: width * .13,
                    width: padWidth,
                    child: TearPad(
                      index: index,
                      count: count,
                      leafSize: leafSize,
                      look: look,
                      version: version,
                      label: (i) => context.words.sampleOf(name, labelOf(i)),
                      paintLeaf: (canvas, i) =>
                          _paintSample(canvas, i, context.language),
                      onChanged: onChanged,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.words.pullHint,
              style: context.plain(13, color: colors.soft, weight: 500),
            ),
          ],
        ),
      );
    },
  );

  void _paintSample(Canvas canvas, int i, Language language) {
    final (color, paper) = styleOf(i);
    final kit = look.kit;
    canvas.clipPath(leafOutline);
    kit.paintPaper(canvas, color, paper);
    final label = leafText(
      labelOf(i),
      kit.letters.title.style(
        language,
        62,
        height: 1.1,
        color: kit.sheet(color).ink,
        italic: true,
      ),
      language: language,
    );
    // Some names are too long for a page at this size.
    canvas
      ..translate(leafSize.width / 2, 150)
      ..scale(min(1, 284 / label.width));
    label.paint(canvas, Offset(-label.width / 2, -label.height / 2));
  }
}

class _TrayPainter extends CustomPainter {
  const _TrayPainter(this.look);

  final Look look;

  @override
  void paint(Canvas canvas, Size size) => look.kit.paintTray(canvas, size);

  @override
  bool shouldRepaint(_TrayPainter old) => old.look != look;
}
