import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/looks/looks.dart';

/// What the calendar lies on or hangs on, behind one screen. Every screen has
/// its own, because screens fade over each other.
class Desk extends StatelessWidget {
  const Desk({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = context.look;
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 420),
            // The new one comes in over the old one.
            switchOutCurve: const Threshold(0),
            child: look.kit.hasDesk
                ? CustomPaint(
                    key: ValueKey(look),
                    size: Size.infinite,
                    painter: _DeskPainter(look, _screenOf(context)),
                  )
                : ColoredBox(
                    key: ValueKey(look),
                    color: look.kit.colors.desk,
                    child: const SizedBox.expand(),
                  ),
          ),
        ),
        child,
      ],
    );
  }
}

/// The upper part of the desk once more, over lists that scroll under it. It
/// fades out at its lower edge.
class DeskFade extends StatelessWidget {
  const DeskFade({super.key, required this.size});

  /// Of the whole desk.
  final Size size;

  /// Where it starts to fade, in parts of its height. Paper stands out more from
  /// a drawn desk, so there it is hidden sooner.
  static const _solid = .6, _solidDrawn = .88;

  @override
  Widget build(BuildContext context) {
    final desk = context.colors.desk;
    return context.kit.hasDesk
        ? CustomPaint(
            size: Size.infinite,
            painter: _FadePainter(context.look, size, _screenOf(context)),
          )
        : DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [_solid, 1],
                colors: [desk, desk.withAlpha(0)],
              ),
            ),
          );
  }
}

/// What a desk depends on besides its size.
typedef _Screen = ({double ratio, double margin});

_Screen _screenOf(BuildContext context) => (
  ratio: MediaQuery.devicePixelRatioOf(context),
  margin: MediaQuery.viewPaddingOf(context).bottom,
);

class _DeskPainter extends CustomPainter {
  const _DeskPainter(this.look, this.screen);

  final Look look;
  final _Screen screen;

  @override
  void paint(Canvas canvas, Size size) {
    final image = _pictureOf(look, size, screen);
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  @override
  bool shouldRepaint(_DeskPainter old) =>
      old.look != look || old.screen != screen;
}

class _FadePainter extends CustomPainter {
  const _FadePainter(this.look, this.desk, this.screen);

  final Look look;
  final Size desk;
  final _Screen screen;

  @override
  void paint(Canvas canvas, Size size) {
    final image = _pictureOf(look, desk, screen);
    final scale = image.width / desk.width;
    final corners = [
      for (final y in [
        0.0,
        size.height * DeskFade._solidDrawn,
        size.height,
      ]) ...[Offset(0, y), Offset(size.width, y)],
    ];
    const full = Color(0xFFFFFFFF);
    const none = Color(0x00FFFFFF);
    // Colours at the corners cost less than a layer with a mask.
    canvas.drawVertices(
      ui.Vertices(
        VertexMode.triangleStrip,
        corners,
        textureCoordinates: [for (final corner in corners) corner * scale],
        colors: const [full, full, full, full, none, none],
      ),
      BlendMode.modulate,
      Paint()
        ..shader = ImageShader(
          image,
          TileMode.clamp,
          TileMode.clamp,
          _identity,
          filterQuality: FilterQuality.low,
        ),
    );
  }

  @override
  bool shouldRepaint(_FadePainter old) =>
      old.look != look || old.desk != desk || old.screen != screen;
}

/// A desk has hundreds of lines, so it is drawn once and kept as a picture. Two
/// of them are kept, for when one calendar becomes another.
ui.Image _pictureOf(Look look, Size size, _Screen screen) {
  final (:ratio, :margin) = screen;
  final width = (size.width * ratio).ceil();
  final height = (size.height * ratio).ceil();
  final key = (look, width, height, margin);
  final image =
      _pictures.remove(key) ??
      () {
        final recorder = ui.PictureRecorder();
        look.kit.paintDesk(Canvas(recorder)..scale(ratio), size, margin);
        final picture = recorder.endRecording();
        final image = picture.toImageSync(width, height);
        picture.dispose();
        return image;
      }();
  // The last one used is last, so the first is the one to let go.
  _pictures[key] = image;
  if (_pictures.length > 2) _pictures.remove(_pictures.keys.first)!.dispose();
  return image;
}

final _pictures = <(Look, int, int, double), ui.Image>{};

final _identity = Float64List.fromList([
  1, 0, 0, 0, //
  0, 1, 0, 0,
  0, 0, 1, 0,
  0, 0, 0, 1,
]);
