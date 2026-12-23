import 'dart:math';
import 'dart:ui' show Offset;

import 'package:flutter/foundation.dart';

import 'package:dayleaf/features/tear/logic/leaf_pose.dart';

/// A page that came off and is on its way out.
class FallingLeaf {
  FallingLeaf(this.index, this.pose, this.velocity)
    : _spin = (velocity.dx / 900).clamp(-1.6, 1.6) + (pose.fromLeft ? .5 : -.5);

  final int index;
  LeafPose pose;
  Offset velocity;
  final double _spin;
  double _age = 0;

  bool get isGone => pose.pull.dy > 1500 || _age > 2;

  void step(double dt) {
    _age += dt;
    velocity += Offset(0, 3400 * dt);
    pose = LeafPose(
      pull: pose.pull + velocity * dt,
      rip: min(1, pose.rip + dt * 9),
      fromLeft: pose.fromLeft,
      free: min(1, pose.free + dt * 8),
      turn: pose.turn + _spin * dt,
      roll: .75 * sin(_age * 5) * min(_age * 3, 1),
    );
  }
}

enum _Grip { none, tearing, bending, returning }

/// Moves the pages of a pad: tearing one off, letting go too soon, or bringing
/// the one before back. Knows nothing about drawing.
class TearMotion extends ChangeNotifier {
  TearMotion({required this.index, this.count, this.onChanged, this.onTick});

  int index;

  /// Null for a pad without an end.
  final int? count;
  final ValueChanged<int>? onChanged;

  /// Called for each few holes that tear.
  final VoidCallback? onTick;

  final List<FallingLeaf> falling = [];
  LeafPose top = const LeafPose();

  /// The page before, on its way back, and how far above the pad it still is.
  double? returning;

  _Grip _grip = _Grip.none;
  Offset _drag = Offset.zero;
  double _returnSpeed = 0;
  bool _landing = false;
  bool _leaving = false;
  bool _springBack = false;
  int _ticks = 0;
  bool _held = false;

  static const _above = 560.0;
  static const _ripStart = 14.0;
  static const _ripLength = 130.0;
  static const _maxFalling = 4;

  bool get canTear => count == null || index < count! - 1;
  bool get canReturn => count == null || index > 0;
  bool get isMoving =>
      falling.isNotEmpty ||
      _springBack ||
      (returning != null && (_landing || _leaving));

  /// How far the page on top is from being gone, from 0 to 1.
  double get progress => returning != null
      ? 1 - (returning! / _above).clamp(0.0, 1.0)
      : max(top.rip, top.free);

  void grab({required bool onLeft}) {
    _held = true;
    if (_landing) _land();
    if (_leaving) _leave();
    _springBack = false;
    _drag = Offset.zero;
    _ticks = 0;
    _grip = _Grip.none;
    top = LeafPose(fromLeft: onLeft);
    notifyListeners();
  }

  void drag(Offset delta) {
    _drag += delta;
    if (_grip == _Grip.none) {
      if (_drag.distance < 4) return;
      final down = _drag.dy > 0 && _drag.dy > _drag.dx.abs();
      _grip = switch (down) {
        true when canReturn => _Grip.returning,
        // The first and the last page bend but hold.
        true => _Grip.bending,
        false => canTear ? _Grip.tearing : _Grip.bending,
      };
    }
    if (_grip == _Grip.returning) {
      returning = (_above - _drag.dy * 1.9).clamp(0.0, _above);
    } else {
      final pull = _drag.distance;
      final wanted = ((pull - _ripStart) / _ripLength).clamp(0.0, 1.0);
      final rip = _grip == _Grip.tearing ? max(top.rip, wanted) : 0.0;
      final ticks = (rip * 9).floor();
      if (ticks > _ticks) {
        _ticks = ticks;
        onTick?.call();
      }
      top = LeafPose(
        pull: _drag,
        rip: rip,
        fromLeft: top.fromLeft,
        free: rip < 1 ? 0 : min(1, top.free + .16),
        turn: rip < 1 ? 0 : (_drag.dx / 900).clamp(-.35, .35),
      );
    }
    notifyListeners();
  }

  void release(Offset velocity) {
    _held = false;
    switch (_grip) {
      case _Grip.returning:
        final keep = returning! < _above * .72 || velocity.dy > 500;
        _landing = keep;
        _leaving = !keep;
        _returnSpeed = keep ? -velocity.dy.abs() : 600;
      case _Grip.tearing:
        final flung = velocity.distance > 550 && _drag.distance > 20;
        if (top.rip > .5 || flung) {
          _tearOff(velocity);
        } else {
          _springBack = true;
        }
      case _Grip.bending:
        _springBack = true;
      case _Grip.none:
        break;
    }
    _grip = _Grip.none;
    notifyListeners();
  }

  /// Bends the page a little without a finger, from 0 to 1. A finger comes first.
  void nudge(double amount) {
    if (_held || isMoving || returning != null) return;
    top = amount <= 0
        ? const LeafPose()
        : LeafPose(pull: const Offset(-22, -64) * amount, fromLeft: false);
    notifyListeners();
  }

  /// Tears the top page off without a finger.
  void tearNext() {
    if (!canTear) return;
    _tearOff(const Offset(-160, -780));
    notifyListeners();
  }

  /// Puts the page before back without a finger.
  void putBack() {
    if (_landing) _land();
    if (!canReturn) return;
    _leaving = false;
    returning = _above;
    _returnSpeed = -600;
    _landing = true;
    notifyListeners();
  }

  /// Shows another page at once.
  void jumpTo(int next) {
    if (next == index) return;
    index = next;
    top = const LeafPose();
    returning = null;
    _landing = false;
    _leaving = false;
    _springBack = false;
    notifyListeners();
  }

  void step(double seconds) {
    final dt = min(seconds, 1 / 30);
    for (final leaf in falling) {
      leaf.step(dt);
    }
    falling.removeWhere((leaf) => leaf.isGone);

    if (_springBack) {
      final keep = exp(-dt * 16);
      final pull = top.pull * keep;
      _springBack = pull.distance > .5;
      top = _springBack
          ? LeafPose(pull: pull, rip: top.rip * keep, fromLeft: top.fromLeft)
          : const LeafPose();
    }
    if (_leaving) {
      _returnSpeed += 4000 * dt;
      returning = returning! + _returnSpeed * dt;
      if (returning! >= _above) _leave();
    }
    if (_landing) {
      _returnSpeed -= 5200 * dt;
      returning = returning! + _returnSpeed * dt;
      if (returning! <= 0) _land();
    }
    notifyListeners();
  }

  void _tearOff(Offset velocity) {
    falling.add(
      FallingLeaf(
        index,
        top,
        Offset(
          velocity.dx.clamp(-700.0, 700.0),
          velocity.dy.clamp(-1050.0, 900.0),
        ),
      ),
    );
    if (falling.length > _maxFalling) falling.removeAt(0);
    top = const LeafPose();
    index++;
    onChanged?.call(index);
  }

  void _leave() {
    returning = null;
    _leaving = false;
  }

  void _land() {
    returning = null;
    _landing = false;
    index--;
    onTick?.call();
    onChanged?.call(index);
  }
}
