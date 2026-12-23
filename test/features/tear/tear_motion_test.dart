import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/features/tear/logic/leaf_pose.dart';
import 'package:dayleaf/features/tear/logic/tear_motion.dart';

const _size = Size(340, 316);

void _drag(TearMotion motion, Offset by, {int steps = 20}) {
  for (var i = 0; i < steps; i++) {
    motion.drag(by / steps.toDouble());
  }
}

void _settle(TearMotion motion) {
  for (var i = 0; i < 400 && motion.isMoving; i++) {
    motion.step(1 / 60);
  }
  expect(motion.isMoving, isFalse);
}

void main() {
  test('a short pull springs back', () {
    final motion = TearMotion(index: 5)..grab(onLeft: true);
    _drag(motion, const Offset(0, -50));
    expect(motion.top.rip, inExclusiveRange(0, .5));
    motion.release(Offset.zero);
    _settle(motion);
    expect(motion.index, 5);
    expect(motion.top.isAtRest, isTrue);
  });

  test('a long pull tears hole by hole and then the page falls', () {
    var ticks = 0;
    final seen = <int>[];
    final motion = TearMotion(
      index: 5,
      onTick: () => ticks++,
      onChanged: seen.add,
    )..grab(onLeft: false);
    _drag(motion, const Offset(0, -200));
    expect(ticks, greaterThanOrEqualTo(8));
    expect(motion.top.free, greaterThan(.9));
    motion.release(const Offset(0, -400));
    expect(seen, [6]);
    expect(motion.falling, hasLength(1));
    _settle(motion);
    expect(motion.falling, isEmpty);
  });

  test('a quick flick is enough', () {
    final motion = TearMotion(index: 0)..grab(onLeft: true);
    _drag(motion, const Offset(0, -40));
    motion.release(const Offset(0, -900));
    expect(motion.index, 1);
  });

  test('pulling down brings the page before back, or lets it go', () {
    final motion = TearMotion(index: 5)..grab(onLeft: true);
    _drag(motion, const Offset(0, 160));
    motion.release(Offset.zero);
    _settle(motion);
    expect(motion.index, 4);

    motion.grab(onLeft: true);
    _drag(motion, const Offset(0, 30));
    motion.release(Offset.zero);
    _settle(motion);
    expect(motion.index, 4);
    expect(motion.returning, isNull);
  });

  test('the ends of a pad hold', () {
    final last = TearMotion(index: 2, count: 3)..grab(onLeft: true);
    _drag(last, const Offset(0, -300));
    last.release(const Offset(0, -2000));
    _settle(last);
    expect(last.index, 2);

    final first = TearMotion(index: 0, count: 3)..grab(onLeft: true);
    _drag(first, const Offset(0, 200));
    first.release(Offset.zero);
    _settle(first);
    expect(first.index, 0);
  });

  test('tearing fast keeps only a few pages in the air', () {
    final motion = TearMotion(index: 0);
    for (var i = 0; i < 12; i++) {
      motion.tearNext();
    }
    expect(motion.index, 12);
    expect(motion.falling.length, lessThanOrEqualTo(4));
  });

  test('holes that are not torn stay where they are', () {
    const pose = LeafPose(pull: Offset(20, -90), rip: .4);
    for (final u in [.4, .6, 1.0]) {
      expect(
        (pose.place(u, 0, _size) - Offset(u * 340, 0)).distance,
        lessThan(.01),
      );
    }
    expect(pose.place(0, 0, _size).dy, lessThan(-3));
    expect(pose.place(.5, 1, _size).dy, lessThan(300));
  });
}
