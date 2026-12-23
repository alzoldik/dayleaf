import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/reminders/logic/reminder_plan.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';

/// How long before the task the phone tells about it, or not at all.
class RemindRow extends StatelessWidget {
  const RemindRow({super.key, required this.minutes, required this.onChanged});

  final int? minutes;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: context.words.remindMe,
    child: SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        children: [
          Center(
            child: AnimatedRotation(
              // It rings a little when it is turned on.
              turns: minutes == null ? 0 : -.03,
              duration: const Duration(milliseconds: 420),
              curve: Curves.elasticOut,
              child: Opacity(
                opacity: minutes == null ? .45 : 1,
                child: const CuteIconView(CuteIcon.bell, size: 29),
              ),
            ),
          ),
          const SizedBox(width: 8),
          for (final time in [...RemindTime.values, null])
            _choice(context, time),
        ],
      ),
    ),
  );

  Widget _choice(BuildContext context, RemindTime? time) {
    final isOn = time?.minutes == minutes;
    return Semantics(
      button: true,
      selected: isOn,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onChanged(time?.minutes);
        },
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 32,
            margin: const EdgeInsetsDirectional.only(end: 4),
            padding: const EdgeInsets.symmetric(horizontal: 11),
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              color: isOn ? context.colors.cloth : context.kit.note.choice,
              shape: context.kit.pickedShape(.8),
            ),
            child: Text(
              context.words.remindName(time?.name ?? 'off'),
              style: context.plain(
                13,
                height: 1.2,
                weight: 700,
                color: isOn ? context.colors.onCloth : context.colors.soft,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
