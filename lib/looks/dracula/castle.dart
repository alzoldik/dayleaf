import 'dart:ui';

import 'package:dayleaf/looks/art/shapes.dart';
import 'package:dayleaf/looks/dracula/shapes.dart';

const _wall = Color(0xFF6A5C92);
const _shade = Color(0xFF463B66);
const _rim = Color(0xFFC3B3EA);
const _dark = Color(0xFF1A1526);

/// The moon with its glow and craters.
void paintMoon(Canvas canvas, Offset at, {double radius = 36}) {
  final k = radius / 36;
  canvas
    ..drawCircle(
      at,
      78 * k,
      Paint()
        ..shader = Gradient.radial(
          at,
          78 * k,
          const [Color(0x59F6E3B4), Color(0x00F6E3B4)],
          const [.42, 1],
        ),
    )
    ..drawCircle(
      at,
      radius,
      Paint()
        ..shader = Gradient.radial(at - Offset(9 * k, 10 * k), 54 * k, const [
          Color(0xFFFFF6DC),
          Color(0xFFE2CD98),
        ]),
    );
  final hollows = Path(), edges = Path();
  for (final (x, y, r) in const [
    (-14.0, 6.0, 8.0),
    (10.0, 16.0, 6.0),
    (14.0, -10.0, 8.6),
    (-8.0, -17.0, 4.6),
    (0.0, 25.0, 3.4),
    (-2.0, 1.0, 3.0),
  ]) {
    final hollow = Rect.fromCircle(
      center: at + Offset(x, y) * k,
      radius: r * k,
    );
    hollows.addOval(hollow);
    edges.addArc(hollow, 2.6, 2.4);
  }
  canvas
    ..drawPath(hollows, fill(const Color(0x73CDB47C)))
    ..drawPath(edges, pen(const Color(0x80A88F58), .9 * k));
}

/// Bats in front of the moon and next to it.
void paintMoonBats(Canvas canvas, Offset at) => canvas
  ..drawPath(
    moved(batShape, at + const Offset(-6, -3), scale: .98, angle: -.16),
    fill(_dark),
  )
  ..drawPath(
    moved(batShape, at + const Offset(19, 24), scale: .56, angle: .22),
    fill(_dark),
  )
  ..drawPath(
    moved(batShape, at + const Offset(-47, 30), scale: .5, angle: .1),
    fill(const Color(0xFF8B79BC)),
  )
  ..drawPath(
    moved(batShape, at + const Offset(30, 58), scale: .44, angle: -.2),
    fill(const Color(0xFF8B79BC)),
  );

/// On its rock, 150 high above the origin.
void paintCastle(Canvas canvas) {
  canvas
    ..drawPath(
      lines([
        -48, 0, -44, -14, -36, -20, -32, -36, -22, -42, 24, -42, 30, -30, //
        38, -24, 44, -9, 50, 0,
      ], close: true),
      fill(const Color(0xFF372E50)),
    )
    ..drawPath(
      lines([
        2, -42, 24, -42, 30, -30, 38, -24, 44, -9, 50, 0, 20, 0, 24, -14, //
        10, -26,
      ], close: true),
      fill(const Color(0xFF4A3F69)),
    );
  _tower(canvas, 4, 15, -80, -108, 30, flag: true);

  // The hall between the towers.
  final hall = Path()
    ..moveTo(-20, -40)
    ..lineTo(-20, -84);
  for (var x = -20.0; x < 21; x += 8.2) {
    hall
      ..lineTo(x, -89)
      ..lineTo(x + 4.4, -89)
      ..lineTo(x + 4.4, -84)
      ..lineTo(x + 8.2, -84);
  }
  hall
    ..lineTo(21, -40)
    ..close();
  final bricks = Path();
  for (var row = 0; row < 8; row++) {
    for (var x = -18.0 + (row.isOdd ? 5 : 0); x < 20; x += 12) {
      if ((row * 3 + x.round()) % 5 > 2) continue;
      bricks
        ..moveTo(x, -79.0 + row * 5)
        ..relativeLineTo(6, 0);
    }
  }
  canvas
    ..drawPath(hall, fill(_wall))
    ..save()
    ..clipPath(hall)
    ..drawRect(const Rect.fromLTRB(-22, -92, -4, -38), fill(_shade))
    ..drawPath(bricks, pen(const Color(0x59281F3E), .8))
    ..restore();
  _tower(canvas, -24, 15, -36, -92, 27);
  _tower(canvas, 25, 13, -36, -78, 23);
  for (final (x, y, w, h) in const [
    (-24.0, -76.0, 4.4, 8.0),
    (-24.0, -58.0, 3.6, 6.4),
    (4.0, -98.0, 4.0, 7.4),
    (-6.0, -70.0, 4.4, 8.0),
    (9.0, -70.0, 4.4, 8.0),
    (25.0, -64.0, 3.8, 7.0),
  ]) {
    paintLitWindow(canvas, Offset(x, y), Size(w, h));
  }

  final door = Path()
    ..moveTo(-5, -41)
    ..lineTo(-5, -50)
    ..arcToPoint(const Offset(8, -50), radius: const Radius.circular(6.5))
    ..lineTo(8, -41)
    ..close();
  final path = Path()
    ..moveTo(1.5, -41)
    ..cubicTo(6, -34, 22, -32, 14, -24)
    ..cubicTo(6, -17, -16, -18, -8, -10)
    ..cubicTo(-4, -5, 8, -5, 14, -1);
  canvas
    ..drawPath(door, fill(_dark))
    ..drawPath(door, pen(_rim, 1))
    ..drawPath(path, pen(const Color(0xFF9C8BC8), 2.4));
  canvas
    ..save()
    ..translate(40, -14);
  paintBareTree(canvas, .5);
  canvas.restore();
  paintMist(canvas, const Offset(-18, -5), 84);
  paintMist(canvas, const Offset(24, -1), 74);
}

void _tower(
  Canvas canvas,
  double x,
  double width,
  double bottom,
  double top,
  double cone, {
  bool flag = false,
}) {
  final body = Rect.fromLTRB(x - width / 2, top, x + width / 2, bottom);
  final cornice = Rect.fromLTRB(
    body.left - 2.4,
    top - 2,
    body.right + 2.4,
    top + 3,
  );
  final left = cornice.left - 1.4, right = cornice.right + 1.4;
  canvas
    ..drawRect(body, fill(_wall))
    ..drawRect(
      Rect.fromLTRB(body.left, top, x - width * .06, bottom),
      fill(_shade),
    )
    ..drawLine(body.topRight, body.bottomRight, pen(_rim, 1))
    ..drawRect(cornice, fill(_shade))
    ..drawLine(cornice.topRight, cornice.bottomRight, pen(_rim, 1))
    ..drawPath(
      lines([left, top - 2, x, top - cone, right, top - 2], close: true),
      fill(const Color(0xFFB0263A)),
    )
    ..drawPath(
      lines([
        left, top - 2, x, top - cone, x - width * .02, top - 2, //
      ], close: true),
      fill(const Color(0xFF6F1525)),
    );
  if (!flag) return;
  final tip = top - cone;
  canvas
    ..drawLine(Offset(x, tip), Offset(x, tip - 13), pen(_rim, 1))
    ..drawPath(
      lines([x, tip - 13, x + 11, tip - 10, x, tip - 6.4], close: true),
      fill(bright),
    );
}

/// Somebody is at home.
void paintLitWindow(Canvas canvas, Offset at, Size size) {
  final Size(width: w, height: h) = size;
  final arch = Path()
    ..moveTo(at.dx - w / 2, at.dy + h / 2)
    ..lineTo(at.dx - w / 2, at.dy - h / 2 + w / 2)
    ..arcToPoint(
      Offset(at.dx + w / 2, at.dy - h / 2 + w / 2),
      radius: Radius.circular(w / 2),
    )
    ..lineTo(at.dx + w / 2, at.dy + h / 2)
    ..close();
  canvas
    ..drawPath(
      arch,
      Paint()
        ..color = const Color(0x99FFB73A)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.4),
    )
    ..drawPath(arch, fill(flame));
}

/// Without a leaf, about 68 high above the origin at a [size] of 1.
void paintBareTree(Canvas canvas, double size, [Color color = _dark]) {
  Path branch(
    double x1,
    double y1,
    double cx,
    double cy,
    double x2,
    double y2,
  ) => moved(curve(x1, y1, cx, cy, x2, y2), Offset.zero, scale: size);
  for (final (path, width) in [
    (branch(0, 0, -5, -24, 4, -52), 4.0),
    (branch(-1, -24, 13, -32, 16, -48), 4.0),
    (branch(0, -36, -12, -44, -12, -58), 4.0),
    (moved(lines([4, -52, 12, -66]), Offset.zero, scale: size), 2.4),
    (moved(lines([4, -52, -4, -68]), Offset.zero, scale: size), 2.4),
    (moved(lines([15, -40, 24, -44]), Offset.zero, scale: size), 2.4),
  ]) {
    canvas.drawPath(path, pen(color, width * size));
  }
}

void paintMist(Canvas canvas, Offset at, double width) => canvas.drawOval(
  Rect.fromCenter(center: at, width: width, height: 11),
  Paint()
    ..color = const Color(0x3DCFC2EE)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
);
