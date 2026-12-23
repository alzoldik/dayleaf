import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/home/presentation/widgets/event_tape.dart';
import 'package:dayleaf/features/home/presentation/widgets/sticker_text.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/logic/event_words.dart';
import 'package:dayleaf/looks/look_kit.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/date_words.dart';
import 'package:dayleaf/shared/language.dart';

/// A task on a strip of the tape that was chosen for it.
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.onTap,
    this.onTick,
    this.isDone = false,
    this.compact = false,
  });

  final DayEvent event;
  final VoidCallback onTap;

  /// Ticks it off, or takes the tick away. Without it there is no box.
  final VoidCallback? onTick;
  final bool isDone;

  /// For the week, where the time goes under the title.
  final bool compact;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(end: isDone ? 1.0 : 0.0),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 440),
    builder: _build,
  );

  Widget _build(BuildContext context, double done, _) {
    final kit = context.kit;
    final colors = kit.task(event.tint);
    final TaskColors(:ink, :text) = kit.fade(colors, done);
    final language = context.language;
    final fromRight = language.isArabic;
    const figures = [FontFeature.tabularFigures()];
    final start = language.clockParts(event.start);
    // Written by hand, in the language it was written in.
    final name = event.nameIn(context.words);
    final written = Language.ofText(name) ?? language;
    final size = compact ? 17.0 : 20.0;
    final under = compact
        ? [
            language.clockRange(event.start, event.end),
            if (event.place.isNotEmpty) event.place,
          ].join('  ')
        : event.place;
    return CustomPaint(
      painter: EventTape(kit, event.tint, done: done, fromRight: fromRight),
      child: Row(
        children: [
          Expanded(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                child: Row(
                  children: [
                    if (compact)
                      const SizedBox(width: 14)
                    else ...[
                      SizedBox(
                        width: 68,
                        child: Text.rich(
                          TextSpan(
                            text: start.time,
                            children: [
                              TextSpan(
                                text: '\n${start.half}',
                                style: TextStyle(
                                  fontSize: fromRight ? 13 : 10.5,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                          style: context
                              .plain(15, height: 1.15, color: ink, weight: 800)
                              .copyWith(fontFeatures: figures),
                        ),
                      ),
                      CustomPaint(
                        size: const Size(1, double.infinity),
                        painter: _Holes(ink.withValues(alpha: .4)),
                      ),
                      const SizedBox(width: 13),
                    ],
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StickerText(
                            name,
                            style: context.letters.hand.style(
                              written,
                              size,
                              height: 1.2,
                              color: text,
                            ),
                            direction: written.direction,
                            pen: colors.ink,
                            crossed: const Interval(
                              0,
                              .62,
                              curve: Curves.easeInOut,
                            ).transform(done),
                            fromRight: written.isArabic,
                          ),
                          if (under.isNotEmpty) ...[
                            SizedBox(
                              height: context.letters.hand.roomBelow(
                                written,
                                size,
                              ),
                            ),
                            Text(
                              under,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context
                                  .plain(
                                    12,
                                    height: 1.2,
                                    color: ink,
                                    weight: 700,
                                  )
                                  .copyWith(fontFeatures: figures),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (event.weekly)
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: 8,
                          end: onTick == null ? 16 : 2,
                        ),
                        child: CuteIconView(
                          CuteIcon.repeat,
                          size: compact ? 17 : 20,
                          label: context.words.everyWeek,
                        ),
                      )
                    else if (onTick == null)
                      const SizedBox(width: 16),
                  ],
                ),
              ),
            ),
          ),
          if (onTick != null)
            Semantics(
              button: true,
              checked: isDone,
              label: context.words.tickOff(name),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTick,
                child: CustomPaint(
                  size: Size(compact ? 44 : 52, double.infinity),
                  painter: _TickPainter(done, colors.ink, kit.tick),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A box drawn by hand, and a tick that comes down on it like a stamp.
class _TickPainter extends CustomPainter {
  const _TickPainter(this.done, this.ink, this.colors);

  final double done;
  final Color ink;
  final ({Color box, Color tick}) colors;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    final box = Path()
      ..moveTo(-9.6, -9)
      ..quadraticBezierTo(0, -11, 10, -9.4)
      ..quadraticBezierTo(10.8, 0, 9.4, 9.8)
      ..quadraticBezierTo(0, 10.4, -9.8, 9.4)
      ..quadraticBezierTo(-10.6, 0, -9.6, -9)
      ..close();
    canvas
      ..drawPath(box, Paint()..color = colors.box)
      ..drawPath(
        box,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      );
    final down = const Interval(.5, 1).transform(done);
    if (down == 0) return;
    canvas.scale(2 - Curves.easeInCubic.transform(down));
    final tick = Path()
      ..moveTo(-6, -1)
      ..quadraticBezierTo(-3.4, 2, -1.6, 6)
      ..quadraticBezierTo(3, -5, 11, -11.5);
    final fade = (down * 2).clamp(0.0, 1.0);
    void draw(Color color, double width) => canvas.drawPath(
      tick,
      Paint()
        ..color = color.withValues(alpha: fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    draw(colors.box, 7);
    draw(colors.tick, 3.8);
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.done != done || old.ink != ink || old.colors != colors;
}

/// A row of holes, as on a ticket.
class _Holes extends CustomPainter {
  const _Holes(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var y = 4.0; y < size.height - 2; y += 5) {
      canvas.drawCircle(Offset(0, y), 1, paint);
    }
  }

  @override
  bool shouldRepaint(_Holes old) => old.color != color;
}
