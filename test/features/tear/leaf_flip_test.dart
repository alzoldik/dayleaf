import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:dayleaf/features/tear/logic/leaf_flip.dart';
import 'package:dayleaf/features/tear/logic/pad_drop.dart';

const _size = Size(340, 316);

void main() {
  test('a page starts flat and ends far away and gone', () {
    final flat = LeafFlip(0).place(_size);
    expect(flat.points.first, Offset.zero);
    expect((flat.points.last - const Offset(340, 316)).distance, lessThan(.01));
    expect(flat.turns, everyElement(0));
    expect(LeafFlip(0).opacity, 1);

    final gone = LeafFlip(1, lean: 1).place(_size);
    expect(gone.points.every((point) => point.dy < 0), isTrue);
    expect(LeafFlip(1).opacity, 0);
  });

  test('its upper edge stays at the holes until it comes off', () {
    final (:points, turns: _) = LeafFlip(.45, lean: -.6).place(_size);
    for (var x = 0; x <= LeafFlip.across; x++) {
      expect(points[x].dy, closeTo(0, .01));
    }
  });

  test('pages follow each other and all are done at the end', () {
    for (final count in [1, 2, 6]) {
      var before = -1.0;
      for (var i = 0; i < count; i++) {
        final (:start, :length) = flipSpan(i, count);
        expect(start, greaterThan(before));
        expect(start + length, lessThanOrEqualTo(1.0001));
        before = start;
      }
      final last = flipSpan(count - 1, count);
      expect(last.start + last.length, closeTo(1, .0001));
    }
  });

  test('the pad falls from above and comes to rest', () {
    expect(dropAt(0).above, 1);
    expect(dropAt(.4).above, inExclusiveRange(0, 1));
    expect(dropAt(1).above, closeTo(0, .001));
    expect(dropAt(1).squash.abs(), lessThan(.001));
  });
}
