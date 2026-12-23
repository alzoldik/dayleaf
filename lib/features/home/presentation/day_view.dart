import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/home/logic/pad_layout.dart';
import 'package:dayleaf/features/home/presentation/widgets/event_card.dart';
import 'package:dayleaf/features/leaf/art/done_stamp.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';
import 'package:dayleaf/features/tear/presentation/tear_pad.dart';
import 'package:dayleaf/shared/date_words.dart';
import 'package:dayleaf/shared/dates.dart';
import 'package:dayleaf/shared/language.dart';

/// Pages are counted from here.
final _firstDay = DateTime(2000);

class DayView extends StatefulWidget {
  const DayView({
    super.key,
    required this.model,
    required this.day,
    required this.layout,
    required this.bottom,
    required this.padHidden,
    required this.inAir,
    required this.onDayChanged,
    required this.onEvent,
    required this.onTick,
    required this.onAdd,
  });

  final JournalModel model;
  final DateTime day;
  final PadLayout layout;

  /// Room kept free for the switch.
  final double bottom;
  final bool padHidden;

  /// While the page of the day is on its way, the pad shows the one below it.
  final ValueNotifier<Set<DateTime>> inAir;
  final ValueChanged<DateTime> onDayChanged;
  final ValueChanged<DayEvent> onEvent;
  final ValueChanged<DayEvent> onTick;
  final VoidCallback onAdd;

  @override
  State<DayView> createState() => _DayViewState();
}

class _DayViewState extends State<DayView> with SingleTickerProviderStateMixin {
  final _progress = ValueNotifier(0.0);
  late final _press = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  /// The day whose stamp comes down right now. Its page gets it after that.
  DateTime? _stampedOn;
  late bool _wasFinished = widget.model.isFinished(widget.day);

  bool _isStamped(DateTime day) =>
      day != _stampedOn && widget.model.isFinished(day);

  @override
  void didUpdateWidget(DayView old) {
    super.didUpdateWidget(old);
    final isFinished = widget.model.isFinished(widget.day);
    final justNow = isFinished && !_wasFinished && old.day == widget.day;
    _wasFinished = isFinished;
    if (!isFinished || old.day != widget.day) _stampedOn = null;
    if (justNow && !MediaQuery.disableAnimationsOf(context)) {
      unawaited(_stamp());
    }
  }

  Future<void> _stamp() async {
    final day = _stampedOn = widget.day;
    _press.value = 0;
    await _press.forward().orCancel.catchError((_) {});
    if (!mounted || _stampedOn != day) return;
    unawaited(HapticFeedback.heavyImpact());
    setState(() => _stampedOn = null);
  }

  @override
  void dispose() {
    _press.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    final day = widget.day;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fromRect(
          rect: widget.layout.below,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: const Interval(.5, 1, curve: Curves.easeOut),
              ),
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, .04),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: _Faint(
              key: ValueKey(day),
              progress: _progress,
              isLeaving: () => widget.day != day,
              child: _Events(
                day: day,
                events: model.eventsOn(day),
                bottom: widget.bottom,
                onEvent: widget.onEvent,
                onTick: widget.onTick,
                onAdd: widget.onAdd,
              ),
            ),
          ),
        ),
        Positioned.fromRect(
          rect: widget.layout.pad,
          child: ValueListenableBuilder(
            valueListenable: widget.inAir,
            builder: (context, inAir, _) {
              final isAway = inAir.contains(day);
              return IgnorePointer(
                ignoring: isAway,
                child: _pad(isAway ? addDays(day, 1) : day),
              );
            },
          ),
        ),
        if (_stampedOn == day)
          Positioned.fromRect(
            rect: widget.layout.leaf,
            child: IgnorePointer(
              child: CustomPaint(painter: _StampPainter(_press, model.style)),
            ),
          ),
      ],
    );
  }

  Widget _pad(DateTime day) {
    final model = widget.model;
    return TearPad(
      index: daysBetween(_firstDay, day),
      leafSize: leafSize,
      look: model.style.look,
      hidden: widget.padHidden,
      version: (
        model.leafVersion,
        _isStamped(addDays(day, -1)),
        _isStamped(day),
        _isStamped(addDays(day, 1)),
        _isStamped(addDays(day, 2)),
      ),
      progress: _progress,
      paintLeaf: (canvas, index) {
        final day = addDays(_firstDay, index);
        paintLeaf(canvas, day, model.style, model.piecesOn(day));
        if (_isStamped(day)) {
          paintDoneStamp(
            canvas,
            leafSize,
            look: model.style.look,
            language: model.style.language,
          );
        }
      },
      label: (index) {
        final day = addDays(_firstDay, index);
        final language = context.language;
        return '${language.longDay(day)} ${language.digits(day.year)}';
      },
      onChanged: (index) => widget.onDayChanged(addDays(_firstDay, index)),
    );
  }
}

/// The stamp on its way down.
class _StampPainter extends CustomPainter {
  _StampPainter(this.press, this.style) : super(repaint: press);

  final Animation<double> press;
  final LeafStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    // The pen crosses the last task out first.
    final down = const Interval(.62, 1).transform(press.value);
    if (down == 0) return;
    canvas.scale(size.width / leafSize.width);
    paintDoneStamp(
      canvas,
      leafSize,
      look: style.look,
      language: style.language,
      press: down,
    );
  }

  @override
  bool shouldRepaint(_StampPainter old) => old.style != style;
}

/// The tasks grow faint while their page is pulled. Once the page is gone they
/// stay that faint until they are away, although the pad is at rest again.
class _Faint extends StatefulWidget {
  const _Faint({
    super.key,
    required this.progress,
    required this.isLeaving,
    required this.child,
  });

  final ValueNotifier<double> progress;
  final ValueGetter<bool> isLeaving;
  final Widget child;

  @override
  State<_Faint> createState() => _FaintState();
}

class _FaintState extends State<_Faint> {
  double _pulled = 0;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.progress,
    builder: (context, progress, child) {
      if (!widget.isLeaving()) _pulled = progress;
      return Opacity(
        opacity: (1 - _pulled * .75).clamp(0.0, 1.0),
        child: child,
      );
    },
    child: widget.child,
  );
}

class _Events extends StatelessWidget {
  const _Events({
    required this.day,
    required this.events,
    required this.bottom,
    required this.onEvent,
    required this.onTick,
    required this.onAdd,
  });

  final DateTime day;
  final List<DayEvent> events;
  final double bottom;
  final ValueChanged<DayEvent> onEvent;
  final ValueChanged<DayEvent> onTick;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 14),
          child: TextButton(
            onPressed: onAdd,
            style: TextButton.styleFrom(foregroundColor: context.colors.soft),
            child: Text(context.words.nothingPlanned),
          ),
        ),
      );
    }
    final height = MediaQuery.textScalerOf(context).scale(54);
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(0, 4, 0, bottom),
      itemCount: events.length,
      separatorBuilder: (_, _) => const SizedBox(height: 7),
      itemBuilder: (context, i) => SizedBox(
        height: height,
        child: EventCard(
          event: events[i],
          isDone: events[i].isDoneOn(day),
          onTap: () => onEvent(events[i]),
          onTick: () => onTick(events[i]),
        ),
      ),
    );
  }
}
