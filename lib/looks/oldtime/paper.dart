import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/looks/art/fibres.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/look_kit.dart';
import 'package:dayleaf/looks/oldtime/shapes.dart';

const _ink = Color(0xFF241A12);

/// A sheet with the second colour of its press, for frames and holidays.
class PrintSheet extends LeafSheet {
  const PrintSheet(super.name, super.paper, super.ink, this.second);

  final Color second;
}

PrintSheet oldtimeSheet(LeafColor color) => switch (color) {
  LeafColor.rice => const PrintSheet(
    'newsprint',
    Color(0xFFF3E6C4),
    _ink,
    poster,
  ),
  LeafColor.petal => const PrintSheet(
    'rosewater',
    Color(0xFFF1CDBB),
    Color(0xFF2B1712),
    Color(0xFFA8261D),
  ),
  LeafColor.mist => const PrintSheet(
    'seaside',
    Color(0xFFCDDDD7),
    Color(0xFF17282B),
    Color(0xFFB02C20),
  ),
  LeafColor.moss => const PrintSheet(
    'pistachio',
    Color(0xFFD6DCB0),
    Color(0xFF20260F),
    Color(0xFFA62A1C),
  ),
  LeafColor.butter => const PrintSheet(
    'saffron',
    Color(0xFFF1D484),
    Color(0xFF2B1D08),
    Color(0xFFA6260F),
  ),
  LeafColor.lilac => const PrintSheet(
    'mulberry',
    Color(0xFFDDCAD0),
    Color(0xFF2A1622),
    Color(0xFF9C2438),
  ),
  LeafColor.night => const PrintSheet(
    'indigo',
    Color(0xFF20344A),
    Color(0xFFF6E9C8),
    Color(0xFFF0A35E),
  ),
};

String oldtimePaperName(LeafPaper paper) => switch (paper) {
  LeafPaper.plain => 'almanac',
  LeafPaper.ruled => 'ledger',
  LeafPaper.dotted => 'patchwork',
  LeafPaper.squared => 'copybook',
};

void paintOldPaper(
  Canvas canvas,
  PrintSheet sheet,
  LeafPaper paper, {
  required bool small,
}) {
  final PrintSheet(:second, :isDark, :ink) = sheet;
  final all = Offset.zero & leafSize;
  final Size(:width, :height) = leafSize;
  canvas.drawRect(all, fill(sheet.paper));
  if (small) {
    // At this size a frame is all that is left to see.
    if (paper == LeafPaper.plain) {
      canvas.drawRect(all.deflate(9), pen(second.withValues(alpha: .7), 4));
    }
    return;
  }
  final age = isDark ? const Color(0xFF0B1420) : const Color(0xFFA8742E);
  final random = Random(11);
  for (var i = 0; i < 26; i++) {
    canvas.drawCircle(
      Offset(random.nextDouble() * width, random.nextDouble() * height),
      14 + random.nextDouble() * 34,
      Paint()
        ..color = age.withValues(alpha: .05)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
  }
  paintFibres(
    canvas,
    leafSize,
    light: isDark ? const Color(0x14FFFFFF) : const Color(0x40FFFFFF),
    dark: isDark ? const Color(0x24000000) : const Color(0x216B4A22),
    count: 700,
  );
  // Old paper turns dark from its edges.
  canvas.drawRect(
    all,
    Paint()
      ..shader = Gradient.radial(
        all.center,
        240,
        [age.withValues(alpha: 0), age.withValues(alpha: isDark ? .4 : .2)],
        const [.6, 1],
      ),
  );

  switch (paper) {
    case LeafPaper.plain:
      _frame(canvas, all, sheet);
    case LeafPaper.ruled:
      final rows = Path(), columns = Path();
      for (var y = 62.0; y < height - 12; y += 15.4) {
        rows
          ..moveTo(0, y)
          ..lineTo(width, y);
      }
      for (final x in [40.0, 43.0, 246.0, 292.0, 295.0]) {
        columns
          ..moveTo(x, 46)
          ..lineTo(x, height);
      }
      canvas
        ..drawPath(
          rows,
          pen((isDark ? ink : indigo).withValues(alpha: .24), .8),
        )
        ..drawPath(columns, pen(second.withValues(alpha: .42), .9))
        ..drawPath(
          Path()
            ..moveTo(0, 46)
            ..lineTo(width, 46)
            ..moveTo(0, 49)
            ..lineTo(width, 49),
          pen(second.withValues(alpha: .6), 1.1),
        );
    case LeafPaper.dotted:
      // Stars that hold on to each other, as on the tents of a feast.
      final stars = Path(), hearts = Path(), diamonds = Path();
      const step = 42.5;
      for (var row = 0; row < 9; row++) {
        for (var column = 0; column < 9; column++) {
          final at = Offset(
            column * step + (row.isOdd ? step / 2 : 0),
            -10 + row * step,
          );
          stars.addPath(tentStar(15), at);
          hearts.addPath(tentStar(7), at);
          diamonds.addPath(sided(4, 5.4), at + const Offset(step / 2, 0));
        }
      }
      canvas
        ..drawPath(stars, pen(second.withValues(alpha: .26), 1))
        ..drawPath(hearts, fill(second.withValues(alpha: .13)))
        ..drawPath(
          diamonds,
          fill((isDark ? ink : indigo).withValues(alpha: .14)),
        );
      final edge = all.deflate(5);
      canvas.drawRect(edge, pen(second.withValues(alpha: .5), 1.2));
    case LeafPaper.squared:
      final net = Path();
      for (var x = 14.0; x < width; x += 13) {
        net
          ..moveTo(x, 0)
          ..lineTo(x, height);
      }
      for (var y = 7.0; y < height; y += 13) {
        net
          ..moveTo(0, y)
          ..lineTo(width, y);
      }
      canvas
        ..drawPath(
          net,
          pen(
            (isDark ? ink : const Color(0xFF4A5DA0)).withValues(alpha: .2),
            .7,
          ),
        )
        ..drawPath(
          lines([width - 27, 0, width - 27, height]),
          pen(second.withValues(alpha: .5), 1),
        );
  }
}

/// Two lines around the page, with a star on each corner.
void _frame(Canvas canvas, Rect all, PrintSheet sheet) {
  final color = sheet.second;
  final outer = all.deflate(7), inner = all.deflate(11);
  Paint line(double width) => pen(color, width)..strokeJoin = StrokeJoin.miter;
  canvas
    ..drawRect(outer, line(2))
    ..drawRect(inner, line(.7));
  for (final corner in [
    inner.topLeft,
    inner.topRight,
    inner.bottomLeft,
    inner.bottomRight,
  ]) {
    final at =
        corner + Offset(corner.dx < 100 ? 1 : -1, corner.dy < 100 ? 1 : -1);
    canvas
      ..drawRect(
        Rect.fromCenter(center: at, width: 15, height: 15),
        fill(sheet.paper),
      )
      ..drawPath(tentStar(7).shift(at), fill(color))
      ..drawCircle(at, 1.9, fill(sheet.paper));
  }
}
