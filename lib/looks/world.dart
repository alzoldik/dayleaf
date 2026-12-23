import 'dart:math';
import 'dart:ui';

import 'package:dayleaf/features/intro/logic/intro_layout.dart';

/// Where the introduction takes place. One day passes there, from dawn to night.
abstract class World {
  const World();

  WorldColors get colors;

  /// The hour from which the clock of the phone has to be white: 4 for never.
  double get darkFrom => 3;

  /// All that is behind the pad, down to the ground it stands on.
  void paintLand(Canvas canvas, Size size, WorldTime time);

  /// What stands in front of the pad.
  void paintFront(Canvas canvas, Size size, WorldTime time);

  void paintSky(
    Canvas canvas,
    Size size,
    WorldTime time, {
    required Hours top,
    required Hours low,
  }) => canvas.drawRect(
    Offset.zero & size,
    Paint()
      ..shader = Gradient.linear(
        Offset.zero,
        Offset(0, time.layout.skyline + 40 * time.unit),
        [top.at(time.hour), low.at(time.hour)],
      ),
  );

  /// Stars that twinkle. [shown] goes from 0 to 1.
  void paintStars(Canvas canvas, Size size, WorldTime time, double shown) {
    if (shown <= 0) return;
    final WorldTime(:layout, :seconds) = time;
    final random = Random(5);
    for (var i = 0; i < 46; i++) {
      final at = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * layout.wordsTop * .72,
      );
      final own = random.nextDouble();
      final shine = .55 + .45 * sin(seconds * (1 + own * 2) + own * 20);
      canvas.drawCircle(
        at,
        (.7 + own * 1.3) * layout.unit,
        Paint()
          ..color = const Color(0xFFFFF1D6)
              .withValues(alpha: shown * shine * .9),
      );
    }
  }

  /// The land that the pad and the words stand on.
  Path groundOf(Size size, WorldTime time) {
    final ground = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width + 8; x += 8) {
      ground.lineTo(x, time.layout.crest(x));
    }
    return ground
      ..lineTo(size.width, size.height)
      ..close();
  }

  /// Draws on the ground at [x], from 0 to 1, in units of a phone 400 wide.
  void onGround(Canvas canvas, WorldTime time, double x, void Function() draw) {
    final layout = time.layout;
    final width = layout.isWide ? layout.size.width * .5 : layout.size.width;
    canvas
      ..save()
      ..translate(x * width, layout.crest(x * width) + 6 * time.unit)
      ..scale(time.unit);
    draw();
    canvas.restore();
  }
}

/// One moment of that day.
class WorldTime {
  const WorldTime(
    this.layout, {
    required this.hour,
    required this.seconds,
    required this.gust,
  });

  final IntroLayout layout;

  /// 0 at dawn, 1 at noon, 2 in the late sun and 3 at night.
  final double hour;

  /// Since the start.
  final double seconds;

  /// Wind, from 0 to 1.
  final double gust;

  double get unit => layout.unit;
}

/// One colour for each of the four hours.
class Hours {
  const Hours(this.dawn, this.noon, this.late, this.night);

  final int dawn, noon, late, night;

  Color at(double hour) {
    final all = [dawn, noon, late, night];
    final from = hour.floor().clamp(0, 2);
    return Color.lerp(
      Color(all[from]),
      Color(all[from + 1]),
      (hour - from).clamp(0.0, 1.0),
    )!;
  }
}

/// The colours of the words, which stand on the ground and in the sky.
class WorldColors {
  const WorldColors({
    required this.title,
    required this.body,
    required this.button,
    required this.onButton,
    required this.corner,
  });

  final Color title;
  final Color body;
  final Color button;
  final Color onButton;

  /// The buttons up in the sky.
  final Color corner;
}
