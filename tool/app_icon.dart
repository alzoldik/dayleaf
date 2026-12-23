// Draws the app icon: flutter test tool/app_icon.dart
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

const _side = 1024.0;

/// The way of the page from its middle to its edges.
const _half = 352.0;

/// How much of the corner is folded back.
const _fold = 244.0;

enum Mood {
  day(
    back: [Color(0xFF4C9473), Color(0xFF2F6B52)],
    paper: [Color(0xFFFFFDF5), Color(0xFFF6EDD8)],
    behind: [Color(0xFFFFFFFF), Color(0xFFE6D8B8)],
    next: [Color(0xFFFF8E6E), Color(0xFFEE6248)],
    ink: Color(0xFF23392F),
    cheek: Color(0xFFFFB9A6),
    shadow: Color(0x66102A1E),
  ),
  night(
    back: [Color(0xFF1E3B31), Color(0xFF0E1F19)],
    paper: [Color(0xFFE9E3CF), Color(0xFFCFC7AE)],
    behind: [Color(0xFFF1ECDB), Color(0xFFB3AA8D)],
    next: [Color(0xFFD9745A), Color(0xFFB84C39)],
    ink: Color(0xFF1D2F27),
    cheek: Color(0xFFDDA28F),
    shadow: Color(0x99040D09),
  ),

  /// Shades that the phone colours itself.
  tinted(
    back: [Color(0xFF000000), Color(0xFF000000)],
    paper: [Color(0xFFFFFFFF), Color(0xFFDCDCDC)],
    behind: [Color(0xFFFFFFFF), Color(0xFFA8A8A8)],
    next: [Color(0xFF9A9A9A), Color(0xFF6E6E6E)],
    ink: Color(0xFF101010),
    cheek: Color(0xFFC9C9C9),
    shadow: Color(0x40000000),
  );

  const Mood({
    required this.back,
    required this.paper,
    required this.behind,
    required this.next,
    required this.ink,
    required this.cheek,
    required this.shadow,
  });

  final List<Color> back;
  final List<Color> paper;

  /// The other side of the page, where it is folded.
  final List<Color> behind;

  /// The page below.
  final List<Color> next;
  final Color ink;
  final Color cheek;
  final Color shadow;
}

Paint _fill(List<Color> colors, Offset from, Offset to) =>
    Paint()..shader = Gradient.linear(from, to, colors);

Paint _shade(Mood mood, double strength, double blur) => Paint()
  ..color = mood.shadow.withValues(alpha: mood.shadow.a * strength)
  ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);

Paint _pen(Color color) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = 22
  ..strokeCap = StrokeCap.round;

/// A calendar page with two round corners and two sharp ones, so it is a leaf
/// too. It was torn from its pad along the holes.
Path _leafPage() {
  const h = _half, tip = 30.0, out = 8.0, round = 430.0, bend = round * .44;
  final page = Path()
    ..moveTo(-h + tip, -h)
    ..lineTo(h - round, -h)
    ..cubicTo(h - bend, -h, h, -h + bend, h, -h + round)
    // The tip leans out a little, as leaves do.
    ..cubicTo(h, h - 120, h + out * .2, h - 70, h + out - 3, h + out - tip)
    ..quadraticBezierTo(h + out, h + out, h + out - tip, h + out - 3)
    ..cubicTo(h - 70, h + out * .2, h - 120, h, -h + round, h)
    ..cubicTo(-h + bend, h, -h, h - bend, -h, h - round)
    ..lineTo(-h, -h + tip)
    ..quadraticBezierTo(-h, -h, -h + tip, -h)
    ..close();
  final holes = Path();
  for (var i = 0; i < 5; i++) {
    holes.addOval(
      Rect.fromCircle(center: Offset(-h + 62 + i * 74, -h + 50), radius: 17),
    );
  }
  return Path.combine(PathOperation.difference, page, holes);
}

void _back(Canvas canvas, Mood mood) => canvas.drawRect(
  Offset.zero & const Size.square(_side),
  Paint()..shader = Gradient.radial(const Offset(400, 300), 900, mood.back),
);

void _front(Canvas canvas, Mood mood) {
  const h = _half, turn = -.09;
  canvas
    ..save()
    ..translate(_side / 2, _side / 2)
    ..rotate(turn)
    ..scale(1.03);
  final whole = _leafPage();
  canvas
    ..drawPath(whole.shift(const Offset(6, 40)), _shade(mood, 1, 34))
    ..drawPath(
      whole,
      _fill(mood.next, const Offset(100, 100), const Offset(h, h)),
    );

  // The page on top ends where it is folded.
  const right = Offset(h, h - _fold - 4), low = Offset(h - _fold - 4, h);
  const bend = Offset(h - _fold * .4, h - _fold * .4);
  final corner = Path()
    ..moveTo(h + 200, right.dy)
    ..lineTo(right.dx + 1, right.dy)
    ..quadraticBezierTo(bend.dx, bend.dy, low.dx, low.dy + 1)
    ..lineTo(low.dx, h + 200)
    ..lineTo(h + 200, h + 200)
    ..close();
  final page = Path.combine(PathOperation.difference, whole, corner);
  canvas
    ..save()
    ..clipPath(whole)
    ..drawPath(page, _shade(mood, .8, 15))
    ..restore()
    ..drawPath(
      page,
      _fill(mood.paper, const Offset(-h, -h), const Offset(h, h)),
    );

  const tip = Offset(h - _fold * .98, h - _fold * .98);
  final fold = Path()
    ..moveTo(right.dx, right.dy)
    ..cubicTo(
      h - _fold * .3,
      h - _fold * .99,
      h - _fold * .62,
      h - _fold * .9,
      tip.dx + 24,
      tip.dy + 5,
    )
    ..quadraticBezierTo(tip.dx - 2, tip.dy - 2, tip.dx + 5, tip.dy + 24)
    ..cubicTo(
      h - _fold * .9,
      h - _fold * .62,
      h - _fold * .99,
      h - _fold * .3,
      low.dx,
      low.dy,
    )
    ..quadraticBezierTo(bend.dx, bend.dy, right.dx, right.dy)
    ..close();
  canvas
    ..save()
    ..clipPath(page)
    ..drawPath(fold.shift(const Offset(-10, -6)), _shade(mood, .55, 20))
    ..restore()
    ..drawPath(
      fold,
      _fill(
        mood.behind,
        Offset.lerp(tip, bend, .25)!,
        Offset.lerp(tip, bend, 1.35)!,
      ),
    )
    // The face leans less than the page.
    ..rotate(-turn * .35);
  _face(canvas, mood);
  canvas.restore();
}

void _face(Canvas canvas, Mood mood) {
  const at = Offset(-30, -30);
  for (final side in [-1.0, 1.0]) {
    final eye = at + Offset(side * 104, 0);
    if (mood == Mood.night) {
      canvas.drawPath(
        Path()
          ..moveTo(eye.dx - 38, eye.dy)
          ..quadraticBezierTo(eye.dx, eye.dy + 40, eye.dx + 38, eye.dy),
        _pen(mood.ink),
      );
    } else {
      canvas
        ..drawOval(
          Rect.fromCenter(center: eye, width: 58, height: 74),
          Paint()..color = mood.ink,
        )
        ..drawCircle(
          eye + const Offset(-9, -16),
          10.5,
          Paint()..color = const Color(0xFFFFFFFF),
        );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: at + Offset(side * 168, 66),
        width: 78,
        height: 48,
      ),
      Paint()..color = mood.cheek,
    );
  }
  canvas.drawPath(
    Path()
      ..moveTo(at.dx - 44, at.dy + 52)
      ..cubicTo(
        at.dx - 28,
        at.dy + 96,
        at.dx + 28,
        at.dy + 96,
        at.dx + 44,
        at.dy + 52,
      ),
    _pen(mood.ink),
  );
}

void _icon(Canvas canvas, Mood mood) {
  _back(canvas, mood);
  _front(canvas, mood);
}

Future<void> _save(
  void Function(Canvas) paint,
  String path, {
  int side = 1024,
  bool isClear = false,
}) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder)..scale(side / _side);
  paint(canvas);
  final image = await recorder.endRecording().toImage(side, side);
  final bytes = await image.toByteData(
    format: isClear ? ImageByteFormat.png : ImageByteFormat.rawRgba,
  );
  final data = bytes!.buffer.asUint8List();
  File(path).writeAsBytesSync(isClear ? data : _opaquePng(data, side));
}

/// The App Store takes no icon with a clear channel, even an unused one.
List<int> _opaquePng(Uint8List rgba, int side) {
  final rows = BytesBuilder();
  for (var y = 0; y < side; y++) {
    rows.addByte(0);
    for (var x = 0; x < side; x++) {
      final at = (y * side + x) * 4;
      rows.add([rgba[at], rgba[at + 1], rgba[at + 2]]);
    }
  }
  List<int> number(int value) =>
      (ByteData(4)..setUint32(0, value)).buffer.asUint8List();
  List<int> chunk(String name, List<int> data) {
    final body = [...name.codeUnits, ...data];
    return [...number(data.length), ...body, ...number(_checksum(body))];
  }

  return [
    ...[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
    ...chunk('IHDR', [...number(side), ...number(side), 8, 2, 0, 0, 0]),
    ...chunk('IDAT', ZLibEncoder(level: 9).convert(rows.takeBytes())),
    ...chunk('IEND', const []),
  ];
}

int _checksum(List<int> data) {
  var sum = 0xFFFFFFFF;
  for (final byte in data) {
    sum ^= byte;
    for (var i = 0; i < 8; i++) {
      sum = sum.isOdd ? (sum >> 1) ^ 0xEDB88320 : sum >> 1;
    }
  }
  return sum ^ 0xFFFFFFFF;
}

void main() {
  testWidgets('draws the icon', (tester) async {
    await tester.runAsync(() async {
      const folder = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';
      for (final mood in Mood.values) {
        await _save((c) => _icon(c, mood), '$folder/icon-${mood.name}.png');
      }
      const android = 'android/app/src/main/res/mipmap-';
      for (final (name, scale) in [
        ('mdpi', 1.0),
        ('hdpi', 1.5),
        ('xhdpi', 2.0),
        ('xxhdpi', 3.0),
        ('xxxhdpi', 4.0),
      ]) {
        final wide = (108 * scale).round();
        await _save(
          (c) => _icon(c, Mood.day),
          '$android$name/ic_launcher.png',
          side: (48 * scale).round(),
        );
        await _save(
          (c) => _back(c, Mood.day),
          '$android$name/ic_launcher_background.png',
          side: wide,
        );
        // Phones cut the edges off in their own shape.
        await _save(
          (c) => _front(
            c
              ..translate(_side * .16, _side * .16)
              ..scale(.68),
            Mood.day,
          ),
          '$android$name/ic_launcher_foreground.png',
          side: wide,
          isClear: true,
        );
      }
    });
  });
}
