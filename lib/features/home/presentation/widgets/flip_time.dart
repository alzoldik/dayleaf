import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/home/logic/time_steps.dart';
import 'package:dayleaf/features/home/presentation/widgets/flip_card.dart';
import 'package:dayleaf/shared/date_words.dart';
import 'package:dayleaf/shared/dates.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/lettering.dart';

/// A time of day on two paper cards, with AM and PM next to them.
class FlipTime extends StatelessWidget {
  const FlipTime({
    super.key,
    required this.label,
    required this.minutes,
    required this.onChanged,
  });

  final String label;
  final int minutes;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: context.plain(13, color: AppColors.soft, weight: 600)),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: MediaQuery.withNoTextScaling(
          child: Row(
            children: [
              _cards(context),
              const SizedBox(width: 7),
              _halves(context),
            ],
          ),
        ),
      ),
    ],
  );

  /// The hour is on the left in every language.
  Widget _cards(BuildContext context) => Row(
    textDirection: TextDirection.ltr,
    children: [
      FlipCard(
        text: context.language.digits(hourOnClock(minutes)),
        label: context.words.hourOf(label),
        onStep: (by) => onChanged(stepHour(minutes, by)),
      ),
      SizedBox(
        width: 11,
        child: Text(
          ':',
          textAlign: TextAlign.center,
          style: Lettering.title.style(Language.english, 30, height: 1),
        ),
      ),
      FlipCard(
        text: context.language.digits('${minutes % 60}'.padLeft(2, '0')),
        label: context.words.minutesOf(label),
        onStep: (by) => onChanged(stepMinute(minutes, by)),
      ),
    ],
  );

  Widget _halves(BuildContext context) {
    final language = context.language;
    final now = language.clockParts(minutes).half;
    return Column(
      children: [
        for (final half in [language.am, language.pm])
          Semantics(
            button: true,
            selected: half == now,
            label: context.words.halfOf(label, half),
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: half == now
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onChanged(swapHalf(minutes));
                    },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 36,
                  height: 25,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: half == now
                        ? AppColors.cloth
                        : const Color(0x001D2A24),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    half,
                    style: context.plain(
                      language.isArabic ? 16 : 13,
                      height: 1,
                      color: half == now ? AppColors.card : AppColors.soft,
                      weight: 750,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
