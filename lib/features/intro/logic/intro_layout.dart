import 'dart:math';
import 'dart:ui';

/// Where things stand in the introduction: the pad on a hill, with the words on
/// the hill itself. On a wide screen the hill rises next to the pad.
class IntroLayout {
  IntroLayout(
    this.size, {
    required this.top,
    required double bottom,
    required double textScale,
    this.fromRight = false,
  }) : isWide = _isWide(size),
       _words = _text * pow(max(1, textScale), 2) + _controls + bottom + 18 {
    final ground = isWide ? size.height - 54 : wordsTop;
    final room = ground - top - 66;
    final width = min(
      min(isWide ? size.width * .36 : size.width * .7, 460.0),
      room / padRatio,
    );
    final center = !isWide
        ? size.width / 2
        : size.width * (fromRight ? .75 : .25);
    final sink = 12 * unit;
    pad = Rect.fromLTWH(
      center - width / 2,
      ground + sink - width * padRatio,
      width,
      width * padRatio,
    );
    final before = isWide ? size.width * .52 : 26.0;
    words = Rect.fromLTRB(
      fromRight ? 26 : before,
      wordsTop + 30,
      size.width - (fromRight ? before : 26),
      size.height - bottom - 18,
    );
  }

  static const padRatio = (316 + 24 + 14) / 340;

  /// How high the text is, and what stands below it: something to choose from,
  /// the button and the dots.
  static const _text = 102.0;
  static const _controls = 168.0;

  static bool _isWide(Size size) => size.width > size.height * 1.05;

  /// How far the text can grow before it takes the place of the pad.
  static double largestText(Size size, {required double bottom}) {
    final part = _isWide(size) ? .82 : .62;
    final room = size.height * part - _controls - bottom - 18;
    return sqrt(max(1, room / _text));
  }

  final Size size;

  /// The status bar.
  final double top;
  final bool isWide;

  /// Whether the pad is on the right of a wide screen, where reading starts. The
  /// land is drawn from the left and then mirrored.
  final bool fromRight;

  void mirror(Canvas canvas) {
    if (!isWide || !fromRight) return;
    canvas
      ..translate(size.width, 0)
      ..scale(-1, 1);
  }

  final double _words;

  late final Rect pad;
  late final Rect words;

  double get wordsTop => size.height - _words - 30;

  /// Drawings are made for a phone 400 wide.
  double get unit => (size.shortestSide / 400).clamp(.78, 1.7);

  /// Where the sky ends. A phone on its side keeps some of it too.
  double get skyline =>
      max(wordsTop - 74 * unit, isWide ? size.height * .42 : 0);

  /// One unit of the page on the screen.
  double get leafScale => pad.width / 340;

  Rect get leaf => Rect.fromLTWH(
    pad.left,
    pad.top + 24 * leafScale,
    pad.width,
    316 * leafScale,
  );

  /// The upper edge of the hill in front, before it is mirrored.
  double crest(double x) {
    final wave = 7 * unit * sin(x / size.width * pi * 2.2 + .6);
    if (!isWide) return wordsTop + wave;
    final t = ((x / size.width - .4) / .17).clamp(0.0, 1.0);
    final rise = t * t * (3 - 2 * t);
    return lerpDouble(size.height - 54, wordsTop, rise)! + wave * (1 - rise);
  }
}
