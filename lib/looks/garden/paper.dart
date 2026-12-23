import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/looks/look_kit.dart';

const _ink = Color(0xFF1D2A24);

LeafSheet gardenSheet(LeafColor color) => switch (color) {
  LeafColor.rice => const LeafSheet('rice', Color(0xFFF8F6F0), _ink),
  LeafColor.petal => const LeafSheet('petal', Color(0xFFF3DFDA), _ink),
  LeafColor.mist => const LeafSheet('mist', Color(0xFFDAE6EC), _ink),
  LeafColor.moss => const LeafSheet('moss', Color(0xFFD6DFCC), _ink),
  LeafColor.butter => const LeafSheet('butter', Color(0xFFF7E9BE), _ink),
  LeafColor.lilac => const LeafSheet('lilac', Color(0xFFE4DDEE), _ink),
  LeafColor.night => const LeafSheet(
    'night',
    Color(0xFF22352D),
    Color(0xFFF1EEDF),
  ),
};

/// Paper with a few fibres in it.
void paintSoftPaper(
  Canvas canvas,
  LeafSheet sheet,
  LeafPaper paper, {
  required bool small,
}) {
  canvas.drawRect(Offset.zero & leafSize, Paint()..color = sheet.paper);
  if (small) return;

  // Fibres.
  final random = Random(11);
  final light = Paint()..color = const Color(0x1AFFFFFF);
  final dark = Paint()..color = sheet.ink.withValues(alpha: .035);
  for (var i = 0; i < 420; i++) {
    final at = Offset(
      random.nextDouble() * leafSize.width,
      random.nextDouble() * leafSize.height,
    );
    final along = Offset.fromDirection(
      random.nextDouble() * pi,
      1 + random.nextDouble() * 4,
    );
    canvas.drawLine(at, at + along, i.isEven ? light : dark);
  }

  final print = Paint()
    ..color = sheet.ink.withValues(alpha: sheet.isDark ? .13 : .1)
    ..strokeWidth = .8;
  const gap = 19.0;
  switch (paper) {
    case LeafPaper.plain:
      break;
    case LeafPaper.ruled:
      for (var y = 72.0; y < leafSize.height - 8; y += gap) {
        canvas.drawLine(Offset(12, y), Offset(leafSize.width - 12, y), print);
      }
    case LeafPaper.dotted:
      for (var y = 15.0; y < leafSize.height; y += gap) {
        for (var x = 18.0; x < leafSize.width; x += gap) {
          canvas.drawCircle(Offset(x, y), 1.1, print);
        }
      }
    case LeafPaper.squared:
      for (var y = 15.0; y < leafSize.height; y += gap) {
        canvas.drawLine(Offset(0, y), Offset(leafSize.width, y), print);
      }
      for (var x = 18.0; x < leafSize.width; x += gap) {
        canvas.drawLine(Offset(x, 0), Offset(x, leafSize.height), print);
      }
  }
}
