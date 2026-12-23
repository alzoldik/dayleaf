import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/looks/art/fibres.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/look_kit.dart';
import 'package:dayleaf/looks/workshop/shapes.dart';

const _ink = Color(0xFF22282D);

/// A sheet with the colour of the lines on it.
class PlanSheet extends LeafSheet {
  const PlanSheet(super.name, super.paper, super.ink, this.line);

  final Color line;
}

PlanSheet workshopSheet(LeafColor color) => switch (color) {
  LeafColor.rice => const PlanSheet(
    'chalk',
    Color(0xFFDFE0D9),
    _ink,
    Color(0xFF4A7396),
  ),
  LeafColor.petal => const PlanSheet(
    'rust',
    Color(0xFFE3B9A0),
    Color(0xFF2B1D16),
    Color(0xFF96482A),
  ),
  LeafColor.mist => const PlanSheet(
    'blueprint',
    Color(0xFF1F4A73),
    Color(0xFFEFF5F8),
    Color(0xFFB9D8EC),
  ),
  LeafColor.moss => const PlanSheet(
    'army',
    Color(0xFFBBC0A0),
    Color(0xFF23281C),
    Color(0xFF55623C),
  ),
  LeafColor.butter => const PlanSheet(
    'kraft',
    Color(0xFFDABB8D),
    Color(0xFF2B2013),
    Color(0xFF84562E),
  ),
  LeafColor.lilac => const PlanSheet(
    'steel',
    Color(0xFFBCC3C7),
    Color(0xFF1E2429),
    Color(0xFF4A5F70),
  ),
  LeafColor.night => const PlanSheet(
    'carbon',
    Color(0xFF2C3238),
    Color(0xFFF1EEE6),
    Color(0xFF93A1AA),
  ),
};

String workshopPaperName(LeafPaper paper) => switch (paper) {
  LeafPaper.plain => 'graph',
  LeafPaper.ruled => 'logbook',
  LeafPaper.dotted => 'pegboard',
  LeafPaper.squared => 'isometric',
};

void paintPlanPaper(
  Canvas canvas,
  PlanSheet sheet,
  LeafPaper paper, {
  required bool small,
}) {
  final PlanSheet(:line, :isDark, :ink) = sheet;
  final all = Offset.zero & leafSize;
  final Size(:width, :height) = leafSize;
  canvas.drawRect(all, fill(sheet.paper));
  if (small) return;
  paintFibres(
    canvas,
    leafSize,
    light: isDark ? const Color(0x0DFFFFFF) : const Color(0x26FFFFFF),
    dark: isDark ? const Color(0x1F000000) : const Color(0x0F1E2A33),
  );

  Path grid(Iterable<double> xs, Iterable<double> ys) {
    final path = Path();
    for (final x in xs) {
      path
        ..moveTo(x, 0)
        ..lineTo(x, height);
    }
    for (final y in ys) {
      path
        ..moveTo(0, y)
        ..lineTo(width, y);
    }
    return path;
  }

  final thin = pen(line.withValues(alpha: .17), .6);
  final bold = pen(line.withValues(alpha: .3), .9);
  switch (paper) {
    case LeafPaper.plain:
      Iterable<double> every(double end, double from, {required bool fifth}) =>
          [
            for (var i = 0; i * 10 < end; i++)
              if ((i % 5 == 0) == fifth) from + i * 10,
          ];
      canvas
        ..drawPath(
          grid(every(width, 0, fifth: false), every(height, 6, fifth: false)),
          thin,
        )
        ..drawPath(
          grid(every(width, 0, fifth: true), every(height, 6, fifth: true)),
          bold,
        );
      _cupRing(canvas, isDark);
      _corners(canvas, ink.withValues(alpha: .7));
    case LeafPaper.ruled:
      canvas
        ..drawPath(
          grid(const [], [for (var y = 66.0; y < height - 12; y += 17) y]),
          pen(line.withValues(alpha: .34), .8),
        )
        ..drawPath(
          lines([26, 0, 26, height]),
          pen(orange.withValues(alpha: .6), 1.1),
        )
        ..drawPath(
          lines([29, 0, 29, height]),
          pen(orange.withValues(alpha: .4), .7),
        );
    case LeafPaper.dotted:
      final holes = Path();
      for (var y = 12.0; y < height; y += 20) {
        for (var x = 10.0; x < width; x += 20) {
          holes.addOval(Rect.fromCircle(center: Offset(x, y), radius: 1.9));
        }
      }
      canvas
        ..drawPath(
          holes.shift(const Offset(.5, .7)),
          fill(Color.fromRGBO(255, 255, 255, isDark ? .12 : .55)),
        )
        ..drawPath(holes, fill(ink.withValues(alpha: isDark ? .22 : .26)));
    case LeafPaper.squared:
      const step = 20.0;
      final slope = width / sqrt(3);
      final net = grid([
        for (var x = 0.0; x < width; x += step * sqrt(3) / 2) x,
      ], const []);
      for (var y = -slope; y < height + slope; y += step) {
        net
          ..moveTo(0, y)
          ..lineTo(width, y + slope)
          ..moveTo(0, y)
          ..lineTo(width, y - slope);
      }
      canvas.drawPath(net, pen(line.withValues(alpha: .24), .7));
      _corners(canvas, ink.withValues(alpha: .7));
  }
  if (isDark) {
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        all,
        bottomLeft: const Radius.circular(11),
        bottomRight: const Radius.circular(11),
      ),
      pen(line.withValues(alpha: .4), 2),
    );
  }
}

/// Somebody put a cup down here.
void _cupRing(Canvas canvas, bool isDark) {
  final color = isDark ? const Color(0x24FFFFFF) : const Color(0x1F7A4A22);
  const at = Offset(92, 252);
  canvas
    ..drawArc(
      Rect.fromCircle(center: at, radius: 33),
      .3,
      5.1,
      false,
      pen(color, 4.4)..strokeCap = StrokeCap.butt,
    )
    ..drawArc(
      Rect.fromCircle(center: at, radius: 30.4),
      1.1,
      4.4,
      false,
      pen(color, 1.2)..strokeCap = StrokeCap.butt,
    );
}

/// Where the sheet is to be cut.
void _corners(Canvas canvas, Color color) {
  final marks = Path();
  final Size(:width, :height) = leafSize;
  for (final (x, dx) in [(9.0, 9.0), (width - 9, -9.0)]) {
    for (final (y, dy) in [(11.0, 9.0), (height - 9, -9.0)]) {
      marks
        ..moveTo(x + dx, y)
        ..lineTo(x, y)
        ..lineTo(x, y + dy);
    }
  }
  canvas.drawPath(marks, pen(color, 1));
}
