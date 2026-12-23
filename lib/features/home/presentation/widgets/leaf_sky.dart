import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'package:dayleaf/features/home/logic/leaf_travel.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/leaf/presentation/leaf_thumbs.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';

class _Page {
  _Page(this.flight, this.small, this.large);

  final LeafFlight flight;
  final ui.Image small;

  /// Only when the page is large on one end of its way.
  final ui.Image? large;

  void dispose() {
    small.dispose();
    large?.dispose();
  }
}

/// Moves pages between the views, above both of them.
class LeafSky {
  LeafSky({
    required TickerProvider vsync,
    required this.model,
    required this.thumbs,
  }) : _time = AnimationController(vsync: vsync);

  final JournalModel model;
  final LeafThumbs thumbs;
  final AnimationController _time;
  final inAir = ValueNotifier<Set<DateTime>>(const {});
  List<_Page> _pages = const [];

  double get _seconds =>
      _time.value * (_time.duration ?? Duration.zero).inMicroseconds / 1e6;

  bool get isFlying => _pages.isNotEmpty;

  /// Where a page is right now, so it can turn around in the middle of its way.
  Rect? of(DateTime day) {
    for (final page in _pages) {
      if (page.flight.day == day) return page.flight.at(_seconds).rect;
    }
    return null;
  }

  /// Completes when all of them lie still, and never when others set off before.
  Future<void> send(List<LeafFlight> flights, double pixelRatio) async {
    _clear();
    if (flights.isEmpty) return;
    var last = 0.0;
    _pages = [
      for (final flight in flights)
        () {
          final (from, to) = (flight.from.width, flight.to.width);
          final small = flight.resizes ? (from < to ? from : to) : to;
          last = flight.delay > last ? flight.delay : last;
          return _Page(
            flight,
            // The list may let go of its own picture meanwhile.
            thumbs.of(model, flight.day, small * pixelRatio).clone(),
            flight.resizes
                ? drawLeaf(
                    model,
                    flight.day,
                    ((from > to ? from : to) * pixelRatio).ceil(),
                  )
                : null,
          );
        }(),
    ];
    inAir.value = {for (final flight in flights) flight.day};
    _time.duration = Duration(
      milliseconds: ((LeafFlight.settling + last) * 1000).round(),
    );
    final landed = Completer<void>();
    _time.forward(from: 0).then((_) {
      _clear();
      landed.complete();
    });
    return landed.future;
  }

  /// Everything lies in its place at once.
  void _clear() {
    _time.stop();
    for (final page in _pages) {
      page.dispose();
    }
    _pages = const [];
    inAir.value = const {};
  }

  void dispose() {
    _clear();
    _time.dispose();
    inAir.dispose();
  }

  Widget build() => IgnorePointer(
    child: CustomPaint(size: Size.infinite, painter: _SkyPainter(this)),
  );
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.sky)
    : super(repaint: Listenable.merge([sky._time, sky.inAir]));

  final LeafSky sky;

  @override
  void paint(Canvas canvas, Size size) {
    for (final page in sky._pages) {
      _paintPage(canvas, page);
    }
  }

  void _paintPage(Canvas canvas, _Page page) {
    final (:rect, :angle, :lift) = page.flight.at(sky._seconds);
    final ends = [page.flight.from.width, page.flight.to.width]..sort();
    // 1 when the page is as large as on the pad.
    final growth = page.large == null
        ? 0.0
        : ((rect.width - ends.first) / (ends.last - ends.first)).clamp(
            0.0,
            1.0,
          );
    canvas
      ..save()
      ..translate(rect.center.dx, rect.center.dy)
      ..rotate(angle)
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, 1 + lift * 9),
            width: rect.width * (1 - lift * .04),
            height: rect.height * (1 - lift * .04),
          ),
          const Radius.circular(8),
        ),
        Paint()
          ..color = sky.model.style.kit.colors.shadow.withValues(
            alpha: .12 + lift * .1,
          )
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 1 + lift * 9),
      );
    final target = Rect.fromCenter(
      center: Offset.zero,
      width: rect.width,
      height: rect.width / leafSize.aspectRatio,
    );
    void draw(ui.Image image, double opacity) {
      if (opacity <= 0) return;
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        target,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(0, 0, 0, opacity),
      );
    }

    final large = page.large;
    if (large != null) draw(large, 1);
    draw(page.small, large == null ? 1 : (1 - growth * 2.4).clamp(0.0, 1.0));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.sky != sky;
}
