import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/tear/presentation/pad_parts.dart';
import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/looks/looks.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';

/// All calendars side by side, to choose one of them. Each shows the page of
/// the [day] and has its name below, in its own letters.
class LookShelf extends StatelessWidget {
  const LookShelf({
    super.key,
    required this.style,
    required this.day,
    required this.size,
    required this.ink,
    required this.onChanged,
    this.isHung = false,
  });

  /// The page as it is now. Another calendar has the paper it had before.
  final LeafStyle style;
  final DateTime day;

  /// How large one calendar is.
  final double size;

  /// For the names, and for what they hang on.
  final Color ink;
  final ValueChanged<Look> onChanged;

  /// Whether they hang on hooks. Then they swing when they are touched.
  final bool isHung;

  static const _nameHeight = 24.0;

  static double heightOf(double size, {bool isHung = false}) =>
      size * (1 + _roomAbove(isHung: isHung)) + _nameHeight;

  /// For the string, or for the one that is lifted.
  static double _roomAbove({required bool isHung}) => isHung ? .28 : .1;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: heightOf(size, isHung: isHung),
    child: Row(
      children: [
        for (final look in Look.values)
          Expanded(
            child: _SmallCalendar(
              shelf: this,
              style: style.inLook(look),
              isPicked: look == style.look,
              onTap: () {
                HapticFeedback.selectionClick();
                if (look != style.look) onChanged(look);
              },
            ),
          ),
      ],
    ),
  );
}

class _SmallCalendar extends StatefulWidget {
  const _SmallCalendar({
    required this.shelf,
    required this.style,
    required this.isPicked,
    required this.onTap,
  });

  final LookShelf shelf;
  final LeafStyle style;
  final bool isPicked;
  final VoidCallback onTap;

  @override
  State<_SmallCalendar> createState() => _SmallCalendarState();
}

class _SmallCalendarState extends State<_SmallCalendar>
    with TickerProviderStateMixin {
  late final _lift = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    value: widget.isPicked ? 1 : 0,
  );
  late final _swing = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  ui.Image? _picture;
  Object? _pictureKey;

  @override
  void didUpdateWidget(_SmallCalendar old) {
    super.didUpdateWidget(old);
    if (old.isPicked != widget.isPicked) {
      widget.isPicked ? _lift.forward() : _lift.reverse();
    }
  }

  @override
  void dispose() {
    _lift.dispose();
    _swing.dispose();
    _picture?.dispose();
    super.dispose();
  }

  void _tap() {
    if (widget.shelf.isHung && !MediaQuery.disableAnimationsOf(context)) {
      _swing.forward(from: 0);
    }
    widget.onTap();
  }

  ui.Image _pictureOf(double ratio) {
    final LookShelf(:day, :size) = widget.shelf;
    final LeafStyle(:look, :color, :paper, :parts, :language) = widget.style;
    final key = (look, color, paper, parts, language, day, size, ratio);
    if (key != _pictureKey) {
      _picture?.dispose();
      _picture = _draw(widget.style, day, size * ratio);
      _pictureKey = key;
    }
    return _picture!;
  }

  @override
  Widget build(BuildContext context) {
    final LookShelf(:size, :ink, :isHung) = widget.shelf;
    final look = widget.style.look;
    final name = context.words.calendarName(look.name);
    return Semantics(
      button: true,
      selected: widget.isPicked,
      inMutuallyExclusiveGroup: true,
      label: name,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tap,
        child: Column(
          children: [
            Expanded(
              child: CustomPaint(
                size: Size.infinite,
                painter: _CalendarPainter(
                  picture: _pictureOf(MediaQuery.devicePixelRatioOf(context)),
                  look: look,
                  side: size,
                  ink: ink,
                  isHung: isHung,
                  lift: _lift,
                  swing: _swing,
                ),
              ),
            ),
            Container(
              height: LookShelf._nameHeight,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomCenter,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 260),
                  opacity: widget.isPicked ? 1 : .72,
                  child: Text(
                    name,
                    style: look.kit.letters.title.style(
                      context.language,
                      14.5,
                      height: 1.3,
                      color: ink,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A page with its cover, and some room around it for the edges of the cover.
const _whole = Rect.fromLTRB(-8, -bindingHeight - 8, 348, 324);

ui.Image _draw(LeafStyle style, DateTime day, double pixels) {
  final scale = pixels / leafSize.width;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..scale(scale)
    ..translate(-_whole.left, -_whole.top);
  paintLeaf(canvas, day, style, const [], detail: LeafDetail.thumb);
  if (style.kit.leafEdge case final edge?) {
    canvas.drawPath(
      leafOutline,
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }
  style.kit.paintBinding(canvas, leafSize.width, bindingHeight);
  final picture = recorder.endRecording();
  final image = picture.toImageSync(
    (_whole.width * scale).ceil(),
    (_whole.height * scale).ceil(),
  );
  picture.dispose();
  return image;
}

class _CalendarPainter extends CustomPainter {
  _CalendarPainter({
    required this.picture,
    required this.look,
    required this.side,
    required this.ink,
    required this.isHung,
    required this.lift,
    required this.swing,
  }) : super(repaint: Listenable.merge([lift, swing]));

  final ui.Image picture;
  final Look look;
  final double side;
  final Color ink;
  final bool isHung;
  final Animation<double> lift;
  final Animation<double> swing;

  @override
  void paint(Canvas canvas, Size size) {
    final up = Curves.easeOutBack.transform(lift.value);
    canvas.translate(size.width / 2, isHung ? 3 : size.height - side / 2 - 2);
    if (isHung) {
      canvas.rotate(.13 * sin(swing.value * pi * 5) * pow(1 - swing.value, 2));
      _paintHook(canvas);
      canvas.translate(0, side * .22 + side / 2);
    } else {
      canvas
        ..translate(0, -3 * up)
        ..rotate(-.05 * up);
    }
    canvas.scale(.88 + .12 * up);
    final page = Rect.fromCenter(
      center: Offset.zero,
      width: side,
      height: side * (leafSize.height + bindingHeight) / leafSize.width,
    );
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          page.shift(Offset(0, 2 + 2 * up)).deflate(1),
          Radius.circular(side * .04),
        ),
        Paint()
          ..color = look.kit.colors.shadow.withValues(alpha: .34)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2.5 + 2 * up),
      )
      ..drawImageRect(
        picture,
        Rect.fromLTWH(
          0,
          0,
          picture.width.toDouble(),
          picture.height.toDouble(),
        ),
        Rect.fromLTWH(
          page.left + _whole.left * side / leafSize.width,
          page.top + (_whole.top + bindingHeight) * side / leafSize.width,
          _whole.width * side / leafSize.width,
          _whole.height * side / leafSize.width,
        ),
        Paint()..filterQuality = FilterQuality.medium,
      );
    if (lift.value > .05) {
      canvas
        ..translate(side * .44, side * .42)
        ..scale(up);
      CuteIcon.check.paint(canvas, max(20, side * .3), look.kit.icons);
    }
  }

  /// A nail, and a string from it to both ends of the cover.
  void _paintHook(Canvas canvas) {
    final reach = side * .36;
    canvas
      ..drawPath(
        Path()
          ..moveTo(-reach, side * .24)
          ..lineTo(0, 0)
          ..lineTo(reach, side * .24),
        Paint()
          ..color = ink.withValues(alpha: .55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawCircle(Offset.zero, 2.8, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_CalendarPainter old) =>
      old.picture != picture ||
      old.side != side ||
      old.ink != ink ||
      old.isHung != isHung;
}
