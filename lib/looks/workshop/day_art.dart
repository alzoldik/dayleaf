import 'dart:ui';

import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/looks/workshop/machines.dart';
import 'package:dayleaf/looks/workshop/paper.dart';
import 'package:dayleaf/looks/workshop/pastimes.dart';
import 'package:dayleaf/looks/workshop/plan_ink.dart';
import 'package:dayleaf/looks/workshop/tools.dart';
import 'package:dayleaf/shared/dates.dart';

/// One plan on a page. [at] is for the left side of it.
typedef _Plan = ({void Function(PlanInk ink) draw, Offset at, double size});

_Plan _plan(
  void Function(PlanInk ink) draw,
  double x,
  double y, [
  double size = 1,
]) => (draw: draw, at: Offset(x, y), size: size);

/// Two plans for each day, one on each side of the number.
final List<(_Plan, _Plan)> _plans = [
  (_plan(drawPiston, 54, 186), _plan(drawHelmetPlan, 60, 130, .92)),
  (_plan(drawBicycle, 58, 198, .85), _plan(drawToolbox, 60, 130, .88)),
  (_plan(drawClassicCar, 58, 204, .79), _plan(drawGears, 58, 126, .9)),
  (_plan(drawDrill, 58, 200, .84), _plan(drawScrews, 58, 134, .88)),
  (_plan(drawCamp, 58, 194, .8), _plan(drawPeak, 57, 128, .72)),
  (_plan(drawJeep, 60, 202, .82), _plan(drawTyre, 60, 136, .86)),
  (_plan(drawHammerAndSaw, 60, 186, .86), _plan(drawStool, 57, 134, .72)),
  (_plan(drawPlane, 60, 188, .88), _plan(drawPropeller, 60, 132, .84)),
  (_plan(drawGamepadPlan, 60, 200, .86), _plan(drawArcade, 62, 144, .86)),
  (_plan(drawTactics, 60, 192, .9), _plan(drawBallAndWhistle, 58, 134, .9)),
  (
    _plan(drawSpannerPlan, 55, 152, .96),
    _plan(drawMotorbikePlan, 60, 196, .86),
  ),
  (_plan(drawStopwatch, 60, 188, .9), _plan(drawCaliper, 56, 134, .86)),
];

/// Neighbouring days never share their plans, and after twelve days the two
/// have changed their sides.
void paintPlanArt(Canvas canvas, DateTime day, PlanSheet sheet) {
  final number = daysBetween(DateTime(2000), day);
  final (first, second) = _plans[(number * 5) % _plans.length];
  final isTurned = (number ~/ _plans.length).isOdd;
  for (final (plan, isRight) in [(first, isTurned), (second, !isTurned)]) {
    canvas
      ..save()
      ..translate(
        isRight ? leafSize.width - plan.at.dx : plan.at.dx,
        plan.at.dy,
      )
      ..scale(plan.size);
    plan.draw(PlanInk(canvas, sheet));
    canvas.restore();
  }
}
