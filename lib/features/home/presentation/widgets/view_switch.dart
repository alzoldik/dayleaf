import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';

enum CalendarView {
  month(CuteIcon.month),
  week(CuteIcon.week),
  day(CuteIcon.day);

  const CalendarView(this.icon);

  final CuteIcon icon;
}

class ViewSwitch extends StatelessWidget {
  const ViewSwitch({super.key, required this.view, required this.onChanged});

  final CalendarView view;
  final ValueChanged<CalendarView> onChanged;

  static const height = 66.0;

  @override
  Widget build(BuildContext context) => Container(
    width: 252,
    height: height,
    padding: const EdgeInsets.all(5),
    decoration: ShapeDecoration(
      color: context.colors.card,
      shape: context.kit.shape(1.5),
      shadows: [
        BoxShadow(
          color: context.colors.shadow.withAlpha(0x29),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Stack(
      children: [
        AnimatedAlign(
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutBack,
          alignment: AlignmentDirectional(view.index - 1, 0),
          child: FractionallySizedBox(
            widthFactor: 1 / 3,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: context.colors.picked,
                shape: context.kit.pickedShape(1.5),
              ),
            ),
          ),
        ),
        Row(
          children: [
            for (final item in CalendarView.values)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: item == view,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(item),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CuteIconView(item.icon, size: 28),
                        const SizedBox(height: 1),
                        Text(
                          context.words.viewName(item.name),
                          style: context.plain(
                            11.5,
                            height: 1.2,
                            weight: 700,
                            color: item == view
                                ? context.colors.onPicked
                                : context.colors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}
