import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:dayleaf/features/tear/logic/leaf_flip.dart';
import 'package:dayleaf/features/tear/presentation/flipping_leaf.dart';
import 'package:dayleaf/features/tear/presentation/pad_parts.dart';
import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/looks/looks.dart';

/// A page, and the colour of its other side.
typedef PadPage = ({void Function(Canvas canvas) paint, Color back});

/// A pad whose pages blow over one after the other until the last one is on
/// top. It is as large as a TearPad, so one can take the place of the other.
class RifflePad extends StatefulWidget {
  const RifflePad({
    super.key,
    required this.pages,
    required this.leafSize,
    required this.look,
    this.before,
    required this.wind,
  });

  /// From the one on top to the one that stays.
  final List<PadPage> pages;
  final Size leafSize;
  final Look look;

  /// The calendar it was until now. Its cover turns into the new one in the
  /// middle of the wind.
  final Look? before;

  /// 0 before the first page moves and 1 when the last one is still.
  final Animation<double> wind;

  @override
  State<RifflePad> createState() => _RifflePadState();
}

class _RifflePadState extends State<RifflePad> {
  final _images = <int, ui.Image>{};
  double _resolution = 0;

  @override
  void didUpdateWidget(RifflePad old) {
    super.didUpdateWidget(old);
    if (old.pages != widget.pages) _forget();
  }

  @override
  void dispose() {
    _forget();
    super.dispose();
  }

  void _forget() {
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
  }

  ui.Image _imageOf(int page) => _images[page] ??= () {
    final leaf = widget.leafSize;
    // Pages in between are gone too fast to look at closely.
    final still = page == 0 || page == widget.pages.length - 1;
    final scale = still ? _resolution : _resolution * .5;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(scale);
    canvas.drawRect(
      Rect.fromLTWH(0, leaf.height, leaf.width, backStrip),
      Paint()..color = widget.pages[page].back,
    );
    widget.pages[page].paint(canvas);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      (leaf.width * scale).ceil(),
      ((leaf.height + backStrip) * scale).ceil(),
    );
    picture.dispose();
    return image;
  }();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = constraints.maxWidth / widget.leafSize.width;
      final resolution = scale * MediaQuery.devicePixelRatioOf(context);
      if (resolution != _resolution) {
        _resolution = resolution;
        _forget();
      }
      return CustomPaint(
        size: Size(
          constraints.maxWidth,
          scale * (widget.leafSize.height + bindingHeight + 14),
        ),
        painter: _RifflePainter(this, scale),
      );
    },
  );
}

class _RifflePainter extends CustomPainter {
  _RifflePainter(this.pad, this.scale)
    : pages = pad.widget.pages,
      look = pad.widget.look,
      super(repaint: pad.widget.wind);

  final _RifflePadState pad;
  final double scale;
  final List<PadPage> pages;
  final Look look;

  @override
  void paint(Canvas canvas, Size size) {
    final leaf = pad.widget.leafSize;
    final wind = pad.widget.wind.value;
    final turning = pages.length - 1;
    final flying = <(int, double)>[];
    var top = turning;
    for (var i = turning - 1; i >= 0; i--) {
      final (:start, :length) = flipSpan(i, turning);
      final t = ((wind - start) / length).clamp(0.0, 1.0);
      if (t <= 0) {
        top = i;
      } else if (t < 1) {
        flying.add((i, t));
      }
    }
    canvas
      ..scale(scale)
      ..translate(0, bindingHeight);
    paintLeafStack(canvas, leaf, 3, (_) => pad._imageOf(turning), look.kit);
    final image = pad._imageOf(top);
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(
        0,
        0,
        image.width.toDouble(),
        image.height * leaf.height / (leaf.height + backStrip),
      ),
      Offset.zero & leaf,
      Paint()..filterQuality = FilterQuality.medium,
    );
    _paintBinding(canvas, leaf.width, wind);
    // A page that set off earlier is higher up, so it goes over the others.
    for (final (page, t) in flying) {
      paintFlippingLeaf(
        canvas,
        pad._imageOf(page),
        leaf,
        LeafFlip(Curves.easeInOut.transform(t), lean: page.isEven ? 1 : -.7),
        shadow: look.kit.colors.shadow,
      );
    }
  }

  void _paintBinding(Canvas canvas, double width, double wind) {
    final before = pad.widget.before ?? look;
    // A board with a cover on each side, which turns around its middle.
    final turn = before == look
        ? -1.0
        : cos(pi * ((wind - .25) / .5).clamp(0.0, 1.0));
    canvas
      ..save()
      ..translate(0, -bindingHeight / 2)
      ..scale(1, max(turn.abs(), .02))
      ..translate(0, bindingHeight / 2);
    (turn > 0 ? before : look).kit.paintBinding(canvas, width, bindingHeight);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RifflePainter old) =>
      old.pages != pages || old.scale != scale || old.look != look;
}
