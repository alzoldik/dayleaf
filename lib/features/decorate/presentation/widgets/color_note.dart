import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/leaf/presentation/paper_note.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/date_words.dart';
import 'package:dayleaf/shared/language.dart';

const rainbow = [
  Color(0xFFEF5B4C),
  Color(0xFFF2C230),
  Color(0xFF6DBB5F),
  Color(0xFF49B8C4),
  Color(0xFF5B7BE0),
  Color(0xFFC05BC9),
  Color(0xFFEF5B4C),
];

/// Any colour, picked on a slip of paper. Null when it was tapped away.
Future<int?> pickAnyColor(BuildContext context, int from) => showNote<int>(
  context,
  icon: CuteIcon.palette,
  title: context.words.anyColour,
  children: (context) => [_Picker(from)],
);

class _Picker extends StatefulWidget {
  const _Picker(this.from);

  final int from;

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  late HSVColor _color = HSVColor.fromColor(Color(widget.from));

  void _set({double? hue, double? saturation, double? value}) => setState(() {
    _color = HSVColor.fromAHSV(
      1,
      (hue ?? _color.hue).clamp(0, 359.9),
      (saturation ?? _color.saturation).clamp(0, 1),
      (value ?? _color.value).clamp(0, 1),
    );
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 14),
      _field(
        height: 132,
        label: context.words.colourLight,
        value: _color.value,
        step: .1,
        onStep: (value) => _set(value: value),
        onAt: (at) => _set(saturation: at.dx, value: 1 - at.dy),
        painter: _ShadePainter(_color),
      ),
      const SizedBox(height: 14),
      _field(
        height: 30,
        label: context.words.colourTone,
        value: _color.hue / 360,
        step: 1 / 24,
        onStep: (value) => _set(hue: value * 360),
        onAt: (at) => _set(hue: at.dx * 360),
        painter: _HuePainter(_color.hue),
      ),
      const SizedBox(height: 18),
      FilledButton(
        onPressed: () => Navigator.pop(context, _color.toColor().toARGB32()),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: _color.toColor(),
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.onAction, width: 2),
              ),
            ),
            const SizedBox(width: 10),
            Text(context.words.useColour),
          ],
        ),
      ),
      const SizedBox(height: 8),
    ],
  );

  /// An area to drag on. [onAt] gets the place in parts from 0 to 1.
  Widget _field({
    required double height,
    required String label,
    required double value,
    required double step,
    required ValueChanged<double> onStep,
    required ValueChanged<Offset> onAt,
    required CustomPainter painter,
  }) => LayoutBuilder(
    builder: (context, constraints) {
      void at(Offset point) => onAt(
        Offset(
          (point.dx / constraints.maxWidth).clamp(0, 1),
          (point.dy / height).clamp(0, 1),
        ),
      );
      String said(double value) =>
          context.language.digits('${(value.clamp(0, 1) * 100).round()}%');
      return Semantics(
        slider: true,
        label: label,
        value: said(value),
        increasedValue: said(value + step),
        decreasedValue: said(value - step),
        onIncrease: () => onStep(value + step),
        onDecrease: () => onStep(value - step),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanDown: (details) => at(details.localPosition),
          onPanUpdate: (details) => at(details.localPosition),
          child: CustomPaint(
            size: Size(constraints.maxWidth, height),
            painter: painter,
          ),
        ),
      );
    },
  );
}

void _knob(Canvas canvas, Offset at, Color color) => canvas
  ..drawCircle(
    at + const Offset(0, 1),
    12,
    Paint()
      ..color = const Color(0x4D1D2A24)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
  )
  ..drawCircle(at, 11.5, Paint()..color = const Color(0xFFFFFFFF))
  ..drawCircle(at, 8.5, Paint()..color = color);

class _ShadePainter extends CustomPainter {
  const _ShadePainter(this.color);

  final HSVColor color;

  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(area, const Radius.circular(12));
    final full = HSVColor.fromAHSV(1, color.hue, 1, 1).toColor();
    canvas
      ..drawRRect(
        shape,
        Paint()
          ..shader = LinearGradient(colors: [const Color(0xFFFFFFFF), full])
              .createShader(area),
      )
      ..drawRRect(
        shape,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00000000), Color(0xFF000000)],
          ).createShader(area),
      );
    _knob(
      canvas,
      Offset(color.saturation * size.width, (1 - color.value) * size.height),
      color.toColor(),
    );
  }

  @override
  bool shouldRepaint(_ShadePainter old) => old.color != color;
}

class _HuePainter extends CustomPainter {
  const _HuePainter(this.hue);

  final double hue;

  @override
  void paint(Canvas canvas, Size size) {
    final bar = Rect.fromLTWH(0, 6, size.width, size.height - 12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bar, const Radius.circular(9)),
      Paint()
        ..shader = LinearGradient(
          colors: [
            for (var i = 0; i <= 6; i++)
              HSVColor.fromAHSV(1, i * 60 % 360, .82, .95).toColor(),
          ],
        ).createShader(bar),
    );
    _knob(
      canvas,
      Offset(hue / 360 * size.width, size.height / 2),
      HSVColor.fromAHSV(1, hue, .9, .95).toColor(),
    );
  }

  @override
  bool shouldRepaint(_HuePainter old) => old.hue != hue;
}
