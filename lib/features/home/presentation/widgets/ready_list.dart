import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/home/presentation/widgets/event_tape.dart';
import 'package:dayleaf/features/home/presentation/widgets/sticker_text.dart';
import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/features/planner/data/ready_task.dart';
import 'package:dayleaf/features/planner/logic/event_words.dart';
import 'package:dayleaf/looks/look_kit.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';

/// Tasks to start from, in a few groups. What the user plans most often comes
/// first, when there is something yet.
class ReadyList extends StatefulWidget {
  const ReadyList({
    super.key,
    required this.own,
    required this.picked,
    required this.onOwn,
    required this.onReady,
  });

  final List<DayEvent> own;

  /// The name of the one that was taken.
  final String picked;
  final ValueChanged<DayEvent> onOwn;
  final ValueChanged<ReadyTask> onReady;

  @override
  State<ReadyList> createState() => _ReadyListState();
}

class _ReadyListState extends State<ReadyList> {
  /// Null for the user's own.
  late TaskGroup? _group = widget.own.isEmpty ? TaskGroup.health : null;

  @override
  Widget build(BuildContext context) {
    final words = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (final group in [
              if (widget.own.isNotEmpty) null,
              ...TaskGroup.values,
            ])
              Expanded(child: _tab(group)),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 44,
          child: ListView(
            key: ValueKey(_group),
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.symmetric(vertical: 2),
            children: [
              if (_group case final group?)
                for (final task in group.tasks)
                  _tape(
                    words.readyTask(task.name),
                    task.tint,
                    () => widget.onReady(task),
                  )
              else
                for (final event in widget.own)
                  _tape(
                    event.nameIn(words),
                    event.tint,
                    () => widget.onOwn(event),
                  ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tab(TaskGroup? group) {
    final isOn = group == _group;
    final choice = context.kit.note.choice;
    return Semantics(
      button: true,
      selected: isOn,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _group = group);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 58,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: isOn ? choice : choice.withAlpha(0),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CuteIconView(_iconOf(group), size: 27),
              const SizedBox(height: 2),
              FittedBox(
                child: Text(
                  context.words.groupName(group?.name ?? 'yours'),
                  style: context.plain(
                    11.5,
                    height: 1.2,
                    weight: 700,
                    color: isOn ? context.colors.ink : context.colors.soft,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tape(String name, EventTint tint, VoidCallback onTap) {
    final written = Language.ofText(name) ?? context.language;
    final isPicked = name == widget.picked;
    final kit = context.kit;
    final TaskColors(:text) = kit.task(tint);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 9),
      child: Semantics(
        button: true,
        selected: isPicked,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedScale(
            scale: isPicked ? 1.06 : 1,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            child: Transform.rotate(
              angle: isPicked ? -.03 : 0,
              child: CustomPaint(
                painter: EventTape(
                  kit,
                  tint,
                  fromRight: context.language.isArabic,
                ),
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: StickerText(
                    name,
                    style: context.letters.hand.style(
                      written,
                      17,
                      height: 1.2,
                      color: text,
                    ),
                    direction: written.direction,
                    pen: text,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static CuteIcon _iconOf(TaskGroup? group) => switch (group) {
    null => CuteIcon.heart,
    TaskGroup.health => CuteIcon.dumbbell,
    TaskGroup.work => CuteIcon.laptop,
    TaskGroup.home => CuteIcon.house,
    TaskGroup.people => CuteIcon.people,
    TaskGroup.me => CuteIcon.cup,
  };
}
