import 'dart:math';

import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/customize/presentation/tray_painter.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/tear/presentation/tear_pad.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

/// A tray with a pad of samples. Tearing one off shows the next.
class TrayStep extends StatelessWidget {
  const TrayStep({
    super.key,
    required this.name,
    required this.count,
    required this.index,
    required this.labelOf,
    required this.styleOf,
    required this.version,
    required this.onChanged,
  });

  final String name;
  final int count;
  final int index;
  final String Function(int index) labelOf;
  final (LeafColor, LeafPaper) Function(int index) styleOf;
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
                  const Positioned.fill(
                    child: CustomPaint(painter: TrayPainter()),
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
                              color: i == index
                                  ? AppColors.card
                                  : const Color(0x66FBFCF9),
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
              style: context.plain(13, color: AppColors.soft, weight: 500),
            ),
          ],
        ),
      );
    },
  );

  void _paintSample(Canvas canvas, int i, Language language) {
    final (color, paper) = styleOf(i);
    canvas.clipPath(leafOutline);
    paintPaper(canvas, color, paper);
    final ink = leafInk(color);
    final label = leafText(
      labelOf(i),
      Lettering.title.style(
        language,
        62,
        height: 1.1,
        color: ink,
        italic: true,
      ),
      language: language,
    );
    label.paint(
      canvas,
      Offset((leafSize.width - label.width) / 2, 150 - label.height / 2),
    );
  }
}
