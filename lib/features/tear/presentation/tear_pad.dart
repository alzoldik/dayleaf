import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:dayleaf/features/tear/logic/leaf_pose.dart';
import 'package:dayleaf/features/tear/logic/tear_motion.dart';
import 'package:dayleaf/features/tear/presentation/leaf_mesh.dart';
import 'package:dayleaf/features/tear/presentation/pad_parts.dart';
import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/looks/looks.dart';
import 'package:dayleaf/shared/language.dart';

/// A pad of pages held by the cover of its calendar. Pulling tears the top page off and
/// pulling down brings the one before back.
class TearPad extends StatefulWidget {
  const TearPad({
    super.key,
    required this.index,
    required this.leafSize,
    required this.look,
    required this.paintLeaf,
    required this.version,
    required this.label,
    required this.onChanged,
    this.count,
    this.progress,
    this.hidden = false,
  });

  final int index;
  final int? count;

  /// The size [paintLeaf] draws at. The pad scales it to its own width.
  final Size leafSize;
  final Look look;
  final void Function(Canvas canvas, int index) paintLeaf;

  /// Pages are drawn again when this changes.
  final Object version;
  final String Function(int index) label;
  final ValueChanged<int> onChanged;

  /// Follows the page on top: 0 at rest and 1 when it is gone.
  final ValueNotifier<double>? progress;

  /// Keeps the place of the pad without drawing it.
  final bool hidden;

  static double heightFor(double width, Size leaf) =>
      width / leaf.width * (leaf.height + bindingHeight + 14);

  @override
  State<TearPad> createState() => TearPadState();
}

class TearPadState extends State<TearPad> with SingleTickerProviderStateMixin {
  late final TearMotion _motion;
  late final Ticker _ticker;
  final _images = <int, ui.Image>{};
  Duration _last = Duration.zero;
  double _resolution = 0;

  @override
  void initState() {
    super.initState();
    _motion = TearMotion(
      index: widget.index,
      count: widget.count,
      onChanged: (index) => widget.onChanged(index),
      onTick: HapticFeedback.selectionClick,
    )..addListener(_moved);
    _ticker = createTicker(_tick);
  }

  @override
  void didUpdateWidget(TearPad oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.version != widget.version) _forgetImages();
    _motion.jumpTo(widget.index);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _motion.dispose();
    _forgetImages();
    super.dispose();
  }

  void _moved() {
    // A new index arrives while widgets are being built, when others may not change.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.progress?.value = _motion.progress;
      });
    } else {
      widget.progress?.value = _motion.progress;
    }
    if (_motion.isMoving && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    _motion.step((elapsed - _last).inMicroseconds / 1e6);
    _last = elapsed;
    if (!_motion.isMoving) _ticker.stop();
  }

  void _forgetImages() {
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
  }

  ui.Image _imageOf(int index) => _images[index] ??= () {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(_resolution);
    widget.paintLeaf(canvas, index);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(
      (widget.leafSize.width * _resolution).ceil(),
      (widget.leafSize.height * _resolution).ceil(),
    );
    picture.dispose();
    return image;
  }();

  /// Pages far from the top are drawn again when they are needed.
  void _dropFarImages() {
    final used = {
      for (var i = -1; i <= 2; i++) _motion.index + i,
      for (final leaf in _motion.falling) leaf.index,
    };
    _images.removeWhere((index, image) {
      if (used.contains(index)) return false;
      image.dispose();
      return true;
    });
  }

  /// Tears the top page off, as a pull would.
  void tearNext() => _move(1);

  /// Lifts the page a little, to show that it can be pulled.
  void nudge(double amount) => _motion.nudge(amount);

  void _move(int by) {
    if (MediaQuery.disableAnimationsOf(context)) {
      final next = widget.index + by;
      if (by > 0 ? _motion.canTear : _motion.canReturn) widget.onChanged(next);
    } else {
      by > 0 ? _motion.tearNext() : _motion.putBack();
    }
  }

  Offset _dragged = Offset.zero;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = constraints.maxWidth / widget.leafSize.width;
      final resolution = scale * MediaQuery.devicePixelRatioOf(context);
      if (resolution != _resolution) {
        _resolution = resolution;
        _forgetImages();
      }
      final still = MediaQuery.disableAnimationsOf(context);
      final hasNext = widget.count == null || widget.index < widget.count! - 1;
      final hasPrevious = widget.count == null || widget.index > 0;
      return Semantics(
        container: true,
        label: widget.label(widget.index),
        customSemanticsActions: {
          if (hasNext)
            CustomSemanticsAction(label: context.words.nextPage): () =>
                _move(1),
          if (hasPrevious)
            CustomSemanticsAction(label: context.words.pageBefore): () =>
                _move(-1),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (details) {
            _dragged = Offset.zero;
            if (still) return;
            _motion.grab(
              onLeft: details.localPosition.dx < constraints.maxWidth / 2,
            );
          },
          onPanUpdate: (details) {
            _dragged += details.delta;
            if (!still) _motion.drag(details.delta / scale);
          },
          onPanEnd: (details) {
            if (!still) {
              _motion.release(details.velocity.pixelsPerSecond / scale);
            } else if (_dragged.distance > 40) {
              final down = _dragged.dy > _dragged.dx.abs();
              _move(down ? -1 : 1);
            }
          },
          onPanCancel: () => _motion.release(Offset.zero),
          child: Opacity(
            opacity: widget.hidden ? 0 : 1,
            child: CustomPaint(
              size: Size(
                constraints.maxWidth,
                TearPad.heightFor(constraints.maxWidth, widget.leafSize),
              ),
              painter: _PadPainter(this, scale),
            ),
          ),
        ),
      );
    },
  );
}

class _PadPainter extends CustomPainter {
  _PadPainter(this.pad, this.scale)
    : version = pad.widget.version,
      look = pad.widget.look,
      index = pad.widget.index,
      super(repaint: pad._motion);

  final TearPadState pad;
  final double scale;
  final Object version;
  final Look look;
  final int index;

  Color get _shadow => look.kit.colors.shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final motion = pad._motion;
    final leaf = pad.widget.leafSize;
    final count = pad.widget.count;
    canvas
      ..save()
      ..scale(scale)
      ..translate(0, bindingHeight);

    final left = count == null ? 3 : (count - 1 - motion.index).clamp(0, 3);
    paintLeafStack(
      canvas,
      leaf,
      left,
      (i) => pad._imageOf(motion.index + min(i, 2)),
      look.kit,
    );

    final next = motion.index + 1;
    final lifted = !motion.top.isAtRest;
    if (lifted && motion.canTear) _paintFlat(canvas, leaf, next);
    if (!lifted) {
      _paintFlat(canvas, leaf, motion.index);
    } else if (motion.top.free == 0) {
      _paintTop(canvas, leaf);
    }

    final returning = motion.returning;
    if (returning != null) {
      paintBentLeaf(
        canvas,
        pad._imageOf(motion.index - 1),
        leaf,
        LeafPose(
          pull: Offset(returning * .12, -returning),
          free: 1,
          turn: returning / 2400,
        ),
        shadow: _shadow,
        opacity: (1 - returning / 560).clamp(0.0, 1.0),
      );
    }
    look.kit.paintBinding(canvas, leaf.width, bindingHeight);
    // Once it is off, the page is in front of the cover that held it.
    if (motion.top.free > 0) _paintTop(canvas, leaf);
    for (final falling in motion.falling) {
      paintBentLeaf(
        canvas,
        pad._imageOf(falling.index),
        leaf,
        falling.pose,
        shadow: _shadow,
      );
    }
    canvas.restore();
    pad._dropFarImages();
  }

  void _paintTop(Canvas canvas, Size leaf) => paintBentLeaf(
    canvas,
    pad._imageOf(pad._motion.index),
    leaf,
    pad._motion.top,
    shadow: _shadow,
  );

  void _paintFlat(Canvas canvas, Size leaf, int index) {
    final image = pad._imageOf(index);
    canvas.drawImageRect(
      image,
      _all(image),
      Offset.zero & leaf,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  Rect _all(ui.Image image) =>
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());

  @override
  bool shouldRepaint(_PadPainter old) =>
      old.version != version ||
      old.look != look ||
      old.scale != scale ||
      old.index != index;
}
