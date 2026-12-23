import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/leaf/leaf_text.dart';
import 'package:dayleaf/looks/look_kit.dart';
import 'package:dayleaf/shared/language.dart';

/// Stamps “Every week” on the note, or takes it off.
class WeeklyStamp extends StatefulWidget {
  const WeeklyStamp({super.key, required this.isOn, required this.onChanged});

  final bool isOn;
  final ValueChanged<bool> onChanged;

  @override
  State<WeeklyStamp> createState() => _WeeklyStampState();
}

class _WeeklyStampState extends State<WeeklyStamp>
    with SingleTickerProviderStateMixin {
  late final _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: widget.isOn ? 1 : 0,
  );

  @override
  void didUpdateWidget(WeeklyStamp old) {
    super.didUpdateWidget(old);
    if (old.isOn == widget.isOn) return;
    if (!widget.isOn || MediaQuery.disableAnimationsOf(context)) {
      _press.value = widget.isOn ? 1 : 0;
      return;
    }
    _press.forward(from: 0).then((_) => HapticFeedback.mediumImpact());
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: widget.isOn,
    label: context.words.everyWeek,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => widget.onChanged(!widget.isOn),
      child: CustomPaint(
        size: const Size(104, 52),
        painter: _StampPainter(
          _press,
          widget.isOn,
          context.words.everyWeek,
          context.language,
          context.kit,
        ),
      ),
    ),
  );
}

class _StampPainter extends CustomPainter {
  _StampPainter(this.press, this.isOn, this.words, this.language, this.kit)
    : super(repaint: press);

  final Animation<double> press;
  final bool isOn;
  final String words;
  final Language language;
  final LookKit kit;

  @override
  void paint(Canvas canvas, Size size) {
    final note = kit.note;
    final frame = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 98, height: 38),
      const Radius.circular(8),
    );
    canvas.translate(size.width / 2, size.height / 2);
    // Where the stamp goes, for as long as it is not there.
    if (!isOn || press.value < 1) {
      final edge = Path()..addRRect(frame);
      final dashes = Path();
      for (final line in edge.computeMetrics()) {
        for (var at = 0.0; at < line.length; at += 9) {
          dashes.addPath(line.extractPath(at, at + 5), Offset.zero);
        }
      }
      canvas.drawPath(
        dashes,
        Paint()
          ..color = note.stampPlace
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
      _words(canvas, note.colors.soft);
    }
    if (!isOn) return;

    final down = Curves.easeInCubic.transform(press.value);
    canvas
      ..saveLayer(
        const Rect.fromLTRB(-90, -60, 90, 60),
        Paint()..color = Color.fromRGBO(0, 0, 0, down),
      )
      ..rotate(-.09)
      ..scale(1.9 - .9 * down);
    final ink = Paint()
      ..color = note.colors.accent
      ..style = PaintingStyle.stroke;
    canvas
      ..drawRRect(frame, Paint()..color = note.stampPaper)
      ..drawRRect(frame, ink..strokeWidth = 2.6)
      ..drawRRect(frame.deflate(4), ink..strokeWidth = 1);
    _words(canvas, note.colors.accent);
    // Rubber never prints everywhere.
    final random = Random(6);
    for (var i = 0; i < 60; i++) {
      canvas.drawCircle(
        Offset(random.nextDouble() * 100 - 50, random.nextDouble() * 40 - 20),
        .4 + random.nextDouble() * .7,
        Paint()..color = note.paper,
      );
    }
    canvas.restore();
  }

  void _words(Canvas canvas, Color color) {
    final text = leafText(
      words,
      kit.letters.plain.style(
        language,
        14,
        height: 1.1,
        color: color,
        weight: 800,
      ),
      language: language,
    );
    text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
  }

  @override
  bool shouldRepaint(_StampPainter old) =>
      old.isOn != isOn || old.words != words || old.kit != kit;
}
