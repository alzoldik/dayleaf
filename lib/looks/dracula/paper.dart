import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/looks/art/fibres.dart';
import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/dracula/shapes.dart';
import 'package:dayleaf/looks/look_kit.dart';

/// A sheet with the two colours of its print.
class CryptSheet extends LeafSheet {
  const CryptSheet(super.name, super.paper, super.ink, this.line, this.mark);

  final Color line;
  final Color mark;
}

CryptSheet draculaSheet(LeafColor color) => switch (color) {
  LeafColor.rice => const CryptSheet(
    'violet',
    Color(0xFF362D4A),
    Color(0xFFF4EBDB),
    Color(0xFF7D6CA6),
    Color(0xFFD5293F),
  ),
  LeafColor.petal => const CryptSheet(
    'blood',
    Color(0xFF4F1A28),
    Color(0xFFF9E7DB),
    Color(0xFFA8525F),
    Color(0xFFE9A93A),
  ),
  LeafColor.mist => const CryptSheet(
    'midnight',
    Color(0xFF1F2B47),
    Color(0xFFEDEBF0),
    Color(0xFF5F77AB),
    Color(0xFFC9D3F2),
  ),
  LeafColor.moss => const CryptSheet(
    'graveyard',
    Color(0xFF233B31),
    Color(0xFFEFF0DE),
    Color(0xFF5F8C72),
    Color(0xFF8FD08C),
  ),
  LeafColor.butter => const CryptSheet(
    'amber',
    Color(0xFF4C3315),
    Color(0xFFFCEDCE),
    Color(0xFFA9823F),
    Color(0xFFF08A3C),
  ),
  LeafColor.lilac => const CryptSheet(
    'ash',
    Color(0xFF3B3940),
    Color(0xFFF1EEEA),
    Color(0xFF8A8694),
    Color(0xFFD5293F),
  ),
  LeafColor.night => const CryptSheet(
    'parchment',
    Color(0xFFE9DBBE),
    Color(0xFF3A2418),
    Color(0xFF9C7B52),
    Color(0xFFA01C2E),
  ),
};

String draculaPaperName(LeafPaper paper) => switch (paper) {
  LeafPaper.plain => 'frame',
  LeafPaper.ruled => 'webs',
  LeafPaper.dotted => 'starlight',
  LeafPaper.squared => 'damask',
};

/// Heavy paper that is darker towards its edges.
void paintCryptPaper(
  Canvas canvas,
  CryptSheet sheet,
  LeafPaper paper, {
  required bool small,
}) {
  final CryptSheet(paper: base, :line, :isDark) = sheet;
  final all = Offset.zero & leafSize;
  canvas.drawRect(
    all,
    Paint()
      ..shader = Gradient.linear(all.topCenter, all.bottomCenter, [
        Color.lerp(base, const Color(0xFFFFFFFF), isDark ? .08 : .25)!,
        Color.lerp(base, const Color(0xFF000000), isDark ? .2 : .07)!,
      ]),
  );
  if (!small) {
    paintFibres(
      canvas,
      leafSize,
      light: isDark ? const Color(0x0FFFFFFF) : const Color(0x33FFFFFF),
      dark: isDark ? const Color(0x1F000000) : const Color(0x146B4A22),
      count: 520,
    );
    canvas.drawRect(
      all,
      Paint()
        ..shader = Gradient.radial(
          all.center,
          235,
          isDark
              ? const [Color(0x00000000), Color(0x4D000000)]
              : const [Color(0x008A5A22), Color(0x478A5A22)],
          const [.55, 1],
        ),
    );
  }
  // The page stands out from the dark wall by its edge.
  canvas.drawRRect(
    RRect.fromRectAndCorners(
      all,
      bottomLeft: const Radius.circular(11),
      bottomRight: const Radius.circular(11),
    ),
    pen(isDark ? const Color(0x59CFC2EE) : const Color(0x596B4A22), 2.4),
  );
  if (small) return;
  switch (paper) {
    case LeafPaper.plain:
      paintCutFrame(canvas, all.deflate(8), line, sheet.mark);
    case LeafPaper.ruled:
      final thread = pen(line.withValues(alpha: isDark ? .42 : .5), .9);
      for (final (corner, from, radius) in [
        (all.topLeft, 0.0, 92.0),
        (all.topRight, pi / 2, 128.0),
        (all.bottomRight, pi, 78.0),
        (all.bottomLeft, -pi / 2, 118.0),
      ]) {
        canvas.drawPath(
          webShape(
            corner,
            radius,
            from + .05,
            pi / 2 - .1,
            threads: 7,
            rings: (radius / 19).round(),
          ),
          thread,
        );
      }
    case LeafPaper.dotted:
      final random = Random(6);
      final stars = Path(), dust = Path();
      for (var row = 0; row < 9; row++) {
        for (var column = 0; column < 9; column++) {
          final at = Offset(
            column * 42 + (row.isEven ? 0 : 21) + random.nextDouble() * 9,
            row * 38 + random.nextDouble() * 9,
          );
          (row * 2 + column) % 3 == 0
              ? stars.addPath(star(4, 5.6, 1.5), at)
              : dust.addOval(
                  Rect.fromCircle(
                    center: at,
                    radius: .8 + random.nextDouble() * .7,
                  ),
                );
        }
      }
      canvas
        ..drawPath(stars, fill(line.withValues(alpha: .5)))
        ..drawPath(dust, fill(line.withValues(alpha: .75)));
    case LeafPaper.squared:
      canvas
        ..drawPath(_damask, fill(line.withValues(alpha: .2)))
        ..drawPath(_lattice, pen(line.withValues(alpha: .3), .9));
  }
}

/// A thin frame with its corners cut off and a stone in each.
void paintCutFrame(Canvas canvas, Rect edge, Color line, Color mark) {
  const cut = 13.0;
  canvas.drawPath(
    lines([
      edge.left + cut, edge.top, edge.right - cut, edge.top, //
      edge.right, edge.top + cut, edge.right, edge.bottom - cut,
      edge.right - cut, edge.bottom, edge.left + cut, edge.bottom,
      edge.left, edge.bottom - cut, edge.left, edge.top + cut,
    ], close: true),
    pen(line, .9),
  );
  final inside = edge.deflate(4);
  for (final corner in [
    inside.topLeft,
    inside.topRight,
    inside.bottomLeft,
    inside.bottomRight,
  ]) {
    canvas.drawPath(sided(4, 3.2).shift(corner), fill(mark));
  }
}

const _across = 48.0, _down = 64.0;

/// Leaves around a bat, as on the wallpaper of an old house.
final Path _damask = () {
  Path leaf(double length, double width) => Path()
    ..moveTo(0, 0)
    ..cubicTo(width, -length * .3, width * .8, -length * .8, 0, -length)
    ..cubicTo(-width * .8, -length * .8, -width, -length * .3, 0, 0)
    ..close();
  final one = Path();
  for (final part in [
    moved(leaf(17, 5), const Offset(0, -5)),
    both(moved(leaf(14, 4.4), const Offset(2, -4), angle: .85)),
    both(moved(leaf(11, 3.6), const Offset(3, 9), angle: 1.9)),
    moved(leaf(11, 3.4), const Offset(0, 12), angle: pi),
    moved(batShape, const Offset(0, 3), scale: .46),
  ]) {
    one.addPath(part, Offset.zero);
  }
  final all = Path();
  for (var row = 0; row * _down / 2 < leafSize.height + _down; row++) {
    final from = row.isEven ? 0.0 : _across / 2;
    for (var x = from; x < leafSize.width + _across; x += _across) {
      all.addPath(one, Offset(x, row * _down / 2));
    }
  }
  return all;
}();

/// Lines that swing apart around each group of leaves and meet between them.
final Path _lattice = () {
  final all = Path();
  for (var i = -1; i * _across / 2 < leafSize.width; i++) {
    final middle = (i + .5) * _across / 2;
    final swing = (i.isEven ? 1 : -1) * _across * .23;
    all.moveTo(middle + swing, 0);
    for (var y = 0.0; y <= leafSize.height; y += 4) {
      all.lineTo(middle + swing * cos(2 * pi * y / _down), y);
    }
  }
  return all;
}();
