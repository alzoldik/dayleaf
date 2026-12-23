import 'dart:math';

/// Where something that drops in is: how far above its place, from 1 to 0, and
/// how flat the landing presses it.
({double above, double squash}) dropAt(double t) {
  const landing = .56;
  if (t < landing) {
    final fallen = t / landing;
    return (above: 1 - fallen * fallen, squash: 0);
  }
  final after = (t - landing) / (1 - landing);
  return (
    above: .035 * sin(after * pi) * (1 - after),
    squash: .045 * exp(-after * 5) * cos(after * 9),
  );
}
