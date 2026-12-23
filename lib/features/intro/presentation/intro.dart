import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/intro/logic/intro_layout.dart';
import 'package:dayleaf/features/intro/logic/intro_step.dart';
import 'package:dayleaf/features/intro/presentation/demo_layer.dart';
import 'package:dayleaf/features/intro/presentation/guide.dart';
import 'package:dayleaf/features/intro/presentation/paper_swatches.dart';
import 'package:dayleaf/features/intro/presentation/world_painter.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/leaf/presentation/look_shelf.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';
import 'package:dayleaf/features/tear/logic/pad_drop.dart';
import 'package:dayleaf/features/tear/presentation/riffle_pad.dart';
import 'package:dayleaf/features/tear/presentation/tear_pad.dart';
import 'package:dayleaf/looks/look.dart';
import 'package:dayleaf/looks/looks.dart';
import 'package:dayleaf/shared/date_words.dart';
import 'package:dayleaf/shared/dates.dart';
import 'package:dayleaf/shared/language.dart';

/// Where the guide sits on the cover, before it wakes up and flies off.
const _coverPerch = Offset(170, 118);
const _coverPerchSize = 164.0;

/// The first time in the app: four small scenes over one day, from dawn to
/// night, in which the user tears, sticks and chooses. At the end the pad grows
/// into its place on the day view.
class Intro extends StatefulWidget {
  const Intro({
    super.key,
    required this.model,
    required this.today,
    required this.homePad,
    required this.leaving,
    required this.onDone,
  });

  final JournalModel model;
  final DateTime today;

  /// Where the day view has its pad.
  final Rect homePad;

  /// Runs from 0 to 1 after [onDone] was called.
  final Animation<double> leaving;

  /// With what the user stuck on today's page, the first time only: a page that
  /// is in use already stays as it is.
  final void Function(LeafStyle style, List<LeafPiece> pieces) onDone;

  @override
  State<Intro> createState() => _IntroState();
}

class _IntroState extends State<Intro> with TickerProviderStateMixin {
  AnimationController _clockwork(int milliseconds, {double upper = 1}) =>
      AnimationController(
        vsync: this,
        duration: Duration(milliseconds: milliseconds),
        upperBound: upper,
      );

  late final _arrive = _clockwork(1100);
  late final _hour = _clockwork(1500, upper: 3);
  late final _wind = _clockwork(1500);
  late final _fly = _clockwork(1150);
  late final _demo = _clockwork(3000);
  late final _flip = _clockwork(560);
  late final _gust = _wind.drive(
    TweenSequence([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 25,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 0.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 75,
      ),
    ]),
  );
  late final _dawn = _arrive.drive(
    CurveTween(curve: const Interval(0, .45, curve: Curves.easeOut)),
  );
  late final _wordsIn = _arrive.drive(
    CurveTween(curve: const Interval(.55, 1)),
  );
  late final Ticker _ticker;
  final _clock = ValueNotifier(0.0);
  final _pad = GlobalKey<TearPadState>();

  IntroStep _step = IntroStep.hello;
  int _index = 0;

  /// How far the finger has moved the scene, in the direction of reading.
  late final _pull = AnimationController.unbounded(vsync: this);
  bool _busy = false;
  bool _done = false;
  double _nudge = 0;

  /// What the user chose here.
  late LeafStyle _chosen = widget.model.style;

  /// The calendar that was here before the one that is chosen now.
  late Look _before = _chosen.look;

  /// What was on today's page already.
  late final _own = widget.model.piecesOn(widget.today);

  /// What is on it here, on top of that.
  List<LeafPiece> _stuck = const [];
  final List<(StickerPiece, double)> _falling = [];
  int _drops = 0;

  /// The pages that blow over right now, or null when the pad can be touched.
  List<PadPage>? _riffle;
  late Animation<double> _riffleWind = _wind;

  late IntroLayout _layout;
  Perch? _perch;
  Perch? _perchBefore;

  bool get _still => MediaQuery.disableAnimationsOf(context);
  DateTime get _yesterday => addDays(widget.today, -1);
  bool get _isTorn => _index == 1;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
    _demo.addStatusListener((status) {
      if (status != AnimationStatus.completed || _done || _demoShown) return;
      setState(() {
        _demoShown = true;
        final (:ring, :sticker, :tape) = demoOf(_style.kit, context.language);
        _stuck = [ring, sticker, tape, ..._stuck];
      });
    });
  }

  /// It plays once, also for someone who goes back and forth.
  bool _demoShown = false;

  Language? _language;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_language != context.language) {
      _language = context.language;
      if (_step == IntroStep.hello) {
        _riffle = _coverPages();
      }
    }
    if (_still) {
      _arrive.value = 1;
      _ticker.stop();
    } else if (!_ticker.isActive) {
      unawaited(_ticker.start());
      if (!_arrive.isAnimating && _arrive.value == 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _arrive.forward();
        });
      }
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    for (final controller in [
      _arrive,
      _hour,
      _wind,
      _fly,
      _demo,
      _flip,
      _pull,
    ]) {
      controller.dispose();
    }
    _clock.dispose();
    super.dispose();
  }

  PadPage _pageOf(
    DateTime day,
    LeafStyle style, [
    List<LeafPiece> more = const [],
  ]) {
    final own = day == widget.today ? _own : widget.model.piecesOn(day);
    final pieces = [...own, ...more];
    return (
      paint: (canvas) => paintLeaf(canvas, day, style, pieces),
      back: style.sheet.back,
    );
  }

  PadPage _coverOf(LeafStyle style) =>
      (paint: style.kit.paintCover, back: style.sheet.back);

  /// What lies on the pad at the start, down to yesterday.
  List<PadPage> _coverPages() => [
    _coverOf(_style),
    for (var i = 5; i > 0; i--) _pageOf(addDays(widget.today, -i), _style),
  ];

  LeafStyle get _style => _chosen.inLanguage(widget.model.language);

  void _tick(Duration time) {
    _clock.value = time.inMicroseconds / 1e6;
    if (_step == IntroStep.tear && !_busy && !_isTorn && !_done) {
      final phase = _clock.value % 2.6;
      final amount = phase < 1 ? pow(sin(pi * phase), 2).toDouble() : 0.0;
      if (amount > .001 || _nudge > 0) _pad.currentState?.nudge(amount);
      _nudge = amount > .001 ? amount : 0;
    } else {
      _nudge = 0;
    }
    if (_falling.isEmpty) return;
    final (piece, start) = _falling.first;
    if (_clock.value - start < DemoPainter.landing) return;
    HapticFeedback.lightImpact();
    setState(() {
      _falling.removeAt(0);
      _stuck = [..._stuck, piece];
    });
  }

  Future<void> _run(AnimationController controller) async {
    if (_still) {
      controller.value = controller.upperBound;
    } else {
      await controller.forward(from: 0).orCancel.catchError((_) {});
    }
  }

  void _goTo(IntroStep step) {
    setState(() => _step = step);
    _still
        ? _hour.value = step.index.toDouble()
        : _hour.animateTo(step.index.toDouble(), curve: Curves.easeInOut);
  }

  Future<void> _next() async {
    if (_busy || _done) return;
    switch (_step) {
      case IntroStep.hello:
        _busy = true;
        _goTo(IntroStep.tear);
        _riffleWind = _wind;
        _riffle = _coverPages();
        // The guide leaves the cover first, and the wind comes after it.
        if (!_still) {
          await Future<void>.delayed(const Duration(milliseconds: 380));
          if (!mounted) return;
          unawaited(HapticFeedback.lightImpact());
        }
        await _run(_wind);
        if (!mounted || _done) return;
        setState(() {
          _riffle = null;
          _busy = false;
        });
      case IntroStep.tear when !_isTorn:
        _pad.currentState?.tearNext();
      case IntroStep.tear:
        _goTo(IntroStep.decorate);
        if (!_demoShown) unawaited(_run(_demo));
      case IntroStep.decorate:
        if (_demo.value < 1) _demo.value = 1;
        _goTo(IntroStep.paper);
      case IntroStep.paper:
        _finish(keep: true);
    }
  }

  Future<void> _back() async {
    if (_busy || _done) return;
    switch (_step) {
      case IntroStep.hello:
        break;
      case IntroStep.tear:
        _busy = true;
        final pages = [
          ..._coverPages(),
          if (_isTorn) _pageOf(widget.today, _style, _stuck),
        ];
        // The wind turns, and brings the pages back until the cover is on top.
        _wind.value = 1;
        _goTo(IntroStep.hello);
        setState(() {
          _riffleWind = _wind;
          _riffle = pages;
          _index = 0;
        });
        if (_still) {
          _wind.value = 0;
        } else {
          await _wind.reverse().orCancel.catchError((_) {});
        }
        if (!mounted || _done) return;
        setState(() {
          _riffle = _coverPages();
          _busy = false;
        });
      case IntroStep.decorate:
        if (_demo.value < 1) _demo.value = 1;
        _goTo(IntroStep.tear);
      case IntroStep.paper:
        _goTo(IntroStep.decorate);
    }
  }

  // Swiping. The day follows the finger, so the sun goes up and down with it.

  /// On the pad a finger tears, for as long as there is something to tear.
  bool _maySwipe(Offset at) =>
      !_busy &&
      !_done &&
      (_step != IntroStep.tear || !_layout.pad.inflate(12).contains(at));

  double get _forward => context.language.isArabic ? 1 : -1;

  void _swipe(DragUpdateDetails details) {
    if (_busy || _done) return;
    final width = _layout.size.width;
    _pull.value += details.delta.dx * _forward / width;
    // There is nothing before the first scene, and after the last one only the
    // button goes on. A page that is not torn yet holds the finger back too.
    final isHeld = _pull.value < 0
        ? _step == IntroStep.hello
        : _step == IntroStep.paper || (_step == IntroStep.tear && !_isTorn);
    final way = _pull.value.clamp(-1.0, 1.0) * (isHeld ? .12 : .9);
    _hour.value = (_step.index + way).clamp(0.0, 3.0);
  }

  void _endSwipe([double velocity = 0]) {
    final pull = _pull.value;
    final speed = velocity * _forward / _layout.size.width;
    _pull.animateTo(
      0,
      duration: Duration(milliseconds: _still ? 1 : 240),
      curve: Curves.easeOut,
    );
    if (_busy || _done) return;
    final goesOn = pull > .22 || (speed > .8 && pull > .03);
    final goesBack = pull < -.22 || (speed < -.8 && pull < -.03);
    final before = _step;
    if (goesOn && _step != IntroStep.paper) unawaited(_next());
    if (goesBack) unawaited(_back());
    if (_step == before) _goTo(before);
  }

  /// The user's finger drops the next sticker.
  void _stick(Offset at) {
    if (_step != IntroStep.decorate || _demo.isAnimating) return;
    final stickers = _style.kit.guests.skip(1).toList();
    final piece = StickerPiece(
      sticker: stickers[_drops % stickers.length],
      place: Placement(at, scale: .95, angle: _drops.isEven ? -.16 : .12),
    );
    _drops++;
    setState(() {
      _still
          ? _stuck = [..._stuck, piece]
          : _falling.add((piece, _clock.value));
    });
  }

  /// Another paper or another calendar: what is on top makes way for the same
  /// thing in the new one.
  Future<void> _choose(LeafStyle style) async {
    if (_busy || _done) return;
    final onCover = _step == IntroStep.hello;
    PadPage top() =>
        onCover ? _coverOf(_style) : _pageOf(widget.today, _style, _stuck);
    final before = top();
    setState(() {
      _before = _chosen.look;
      _chosen = style;
      // The leaves of the day the pad stands on show below the cover.
      if (onCover && _still) _riffle = _coverPages();
    });
    if (_still) return;
    final pages = [before, top()];
    setState(() {
      _riffle = pages;
      _riffleWind = _flip;
    });
    await _run(_flip);
    // Another one may have been chosen since.
    if (!mounted || !identical(_riffle, pages) || _done) return;
    setState(() {
      _before = _chosen.look;
      _riffleWind = _wind;
      _riffle = onCover ? _coverPages() : null;
    });
  }

  void _finish({required bool keep}) {
    if (_done) return;
    _done = true;
    HapticFeedback.mediumImpact();
    final pieces = keep && widget.model.isNew ? _stuck : const <LeafPiece>[];
    final style = _style;
    final shown = _isTorn;
    setState(() {
      // Any other page than the one the day view has makes way for it.
      if (!shown || pieces.length != _stuck.length) {
        _riffle = [
          _step == IntroStep.hello
              ? _coverOf(style)
              : _pageOf(
                  shown ? widget.today : _yesterday,
                  style,
                  shown ? _stuck : const [],
                ),
          _pageOf(widget.today, style),
        ];
        _riffleWind = widget.leaving;
      }
    });
    widget.onDone(style, pieces);
  }

  Perch _perchFor(IntroStep step) {
    Offset on(double x, double y) =>
        _layout.leaf.topLeft + Offset(x, y) * _layout.leafScale;
    final small = 62 * _layout.unit;
    if (_done) {
      return (
        at: Offset(_layout.size.width + 90, _layout.top + 40),
        size: small,
      );
    }
    return switch (step) {
      IntroStep.hello => (
        at: on(_coverPerch.dx, _coverPerch.dy),
        size: _coverPerchSize * _layout.leafScale,
      ),
      IntroStep.tear when !_isTorn => (at: on(318, 304), size: small),
      IntroStep.tear => (at: on(302, -48), size: small),
      IntroStep.decorate => (at: on(26, -46), size: small),
      IntroStep.paper => (at: on(312, -50), size: small),
    };
  }

  /// Sends the guide off when its place has changed.
  void _settlePerch() {
    final perch = _perchFor(_step);
    if (_perch == perch) return;
    final sameSize = _perch != null && _layout.size == _lastSize;
    _perchBefore = sameSize ? _perch : perch;
    _perch = perch;
    _lastSize = _layout.size;
    if (!sameSize || _still) {
      _fly.value = 1;
    } else {
      // Animations may not start while widgets are being built.
      _fly.value = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fly.forward(from: 0);
      });
    }
  }

  Size _lastSize = Size.zero;

  Offset _guideShift() {
    final drop = dropAt(_arrive.value).above * (_layout.pad.bottom + 60);
    return Offset(0, -drop) +
        const Offset(-16, -46) * (_nudge * _layout.leafScale);
  }

  @override
  Widget build(BuildContext context) => Dressed(
    look: _style.look,
    child: LayoutBuilder(
      builder: (context, constraints) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: IntroLayout.largestText(
          constraints.biggest,
          bottom: MediaQuery.paddingOf(context).bottom,
        ),
        child: Builder(builder: (context) => _build(context, constraints)),
      ),
    ),
  );

  Widget _build(BuildContext context, BoxConstraints constraints) {
    final kit = _style.kit;
    final safe = MediaQuery.paddingOf(context);
    _layout = IntroLayout(
      constraints.biggest,
      top: safe.top,
      bottom: safe.bottom,
      textScale: MediaQuery.textScalerOf(context).scale(1),
      fromRight: context.language.isArabic,
    );
    _settlePerch();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (_done ? kit.colors.isDark : _step.index >= kit.world.darkFrom)
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: AnimatedBuilder(
        animation: widget.leaving,
        builder: (context, _) {
          final away = widget.leaving.value;
          final here = 1 - const Interval(0, .7).transform(away);
          final words = 1 - const Interval(0, .28).transform(away);
          return RawGestureDetector(
            gestures: {
              _SwipeRecognizer:
                  GestureRecognizerFactoryWithHandlers<_SwipeRecognizer>(
                    () => _SwipeRecognizer(_maySwipe),
                    (swipe) => swipe
                      ..onUpdate = _swipe
                      ..onEnd = ((details) =>
                          _endSwipe(details.primaryVelocity ?? 0))
                      ..onCancel = _endSwipe,
                  ),
            },
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  child: FadeTransition(
                    opacity: _dawn,
                    child: Opacity(
                      opacity: here,
                      child: _world(inFront: false),
                    ),
                  ),
                ),
                _padLayer(away),
                Positioned.fill(
                  child: IgnorePointer(
                    child: FadeTransition(
                      opacity: _dawn,
                      child: Opacity(
                        opacity: here,
                        child: _world(inFront: true),
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: GuidePainter(
                        kit: kit,
                        before: _before.kit,
                        swap: _flip,
                        from: _perchBefore!,
                        to: _perch!,
                        flight: _fly,
                        clock: _clock,
                        shift: _guideShift,
                        unit: _layout.unit,
                        repaint: Listenable.merge([
                          _fly,
                          _clock,
                          _arrive,
                          _flip,
                        ]),
                      ),
                    ),
                  ),
                ),
                if (words > 0)
                  Positioned.fromRect(
                    rect: _layout.words,
                    child: Opacity(opacity: words, child: _words(context)),
                  ),
                if (_step != IntroStep.paper && !_done)
                  PositionedDirectional(
                    top: safe.top + 8,
                    end: 12 + max(safe.left, safe.right),
                    child: _corner(
                      context.words.skip,
                      context.language,
                      () => _finish(keep: false),
                    ),
                  ),
                if (_step == IntroStep.hello && !_done)
                  PositionedDirectional(
                    top: safe.top + 8,
                    start: 12 + max(safe.left, safe.right),
                    child: _otherLanguage(),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// The land of the calendar. That of another one comes in over it.
  Widget _world({required bool inFront}) {
    final look = _style.look;
    return AnimatedSwitcher(
      duration: Duration(milliseconds: _still ? 0 : 640),
      switchOutCurve: inFront ? Curves.linear : const Threshold(0),
      child: CustomPaint(
        key: ValueKey(look),
        size: Size.infinite,
        painter: WorldPainter(
          world: look.kit.world,
          layout: _layout,
          hour: _hour,
          clock: _clock,
          gust: _gust,
          inFront: inFront,
        ),
      ),
    );
  }

  Widget _corner(String text, Language language, VoidCallback onPressed) =>
      TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: _style.kit.world.colors.corner,
          minimumSize: const Size(64, 46),
          textStyle: _style.kit.letters.plain.style(language, 16, weight: 700),
        ),
        child: Text(text),
      );

  /// Offers the other language by its own name.
  Widget _otherLanguage() {
    final other = context.language.isArabic
        ? Language.english
        : Language.arabic;
    return _corner(
      other.ownName,
      other,
      () => widget.model.chooseLanguage(other),
    );
  }

  /// The pad is laid out as large as the day view needs it and only looks
  /// smaller here, so its pages stay sharp while it grows.
  Widget _padLayer(double away) {
    final home = widget.homePad;
    final rect = Rect.lerp(
      _layout.pad,
      home,
      const Interval(.08, .9, curve: Curves.easeInOutCubic).transform(away),
    )!;
    final riffle = _riffle;
    return Positioned.fromRect(
      rect: home,
      child: AnimatedBuilder(
        animation: _arrive,
        builder: (context, child) {
          final (:above, :squash) = dropAt(_arrive.value);
          return Transform(
            transform: Matrix4.identity()
              ..translateByDouble(
                rect.left - home.left,
                rect.top - home.top - above * (rect.bottom + 60),
                0,
                1,
              )
              ..scaleByDouble(
                rect.width / home.width,
                rect.width / home.width,
                1,
                1,
              ),
            child: Transform.scale(
              scaleX: 1 + squash * .5,
              scaleY: 1 - squash,
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          );
        },
        child: IgnorePointer(
          ignoring: _done,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (_step != IntroStep.hello)
                IgnorePointer(
                  ignoring: _step != IntroStep.tear || _busy,
                  child: TearPad(
                    key: _pad,
                    index: _index,
                    count: 2,
                    leafSize: leafSize,
                    look: _style.look,
                    hidden: riffle != null,
                    version: (_style, _stuck),
                    paintLeaf: (canvas, index) => _pageOf(
                      index == 0 ? _yesterday : widget.today,
                      _style,
                      index == 0 ? const [] : _stuck,
                    ).paint(canvas),
                    label: (index) {
                      final day = index == 0 ? _yesterday : widget.today;
                      return context.language.longDay(day);
                    },
                    onChanged: (index) => setState(() => _index = index),
                  ),
                ),
              if (riffle != null)
                RifflePad(
                  pages: riffle,
                  leafSize: leafSize,
                  look: _style.look,
                  before: _before,
                  wind: _riffleWind,
                ),
              if (_step == IntroStep.decorate && !_done)
                Positioned(
                  left: 0,
                  top: 24 * home.width / leafSize.width,
                  width: home.width,
                  height: home.width / leafSize.aspectRatio,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (details) => _stick(
                      details.localPosition * (leafSize.width / home.width),
                    ),
                    child: CustomPaint(
                      painter: DemoPainter(
                        demo: demoOf(_style.kit, context.language),
                        time: _demo,
                        clock: _clock,
                        falling: _falling,
                        pencil: _style.kit.iconsOn(_style.sheet),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The words lean after the finger.
  Widget _pulled(Widget child) => AnimatedBuilder(
    animation: _pull,
    builder: (context, child) => Opacity(
      opacity: (1 - _pull.value.abs() * .7).clamp(0.0, 1.0),
      child: Transform.translate(
        offset: Offset(_pull.value * _forward * _layout.size.width * .4, 0),
        child: child,
      ),
    ),
    child: child,
  );

  Widget _words(BuildContext context) {
    final kit = _style.kit;
    final colors = kit.world.colors;
    final torn = _step == IntroStep.tear && _isTorn;
    final words = context.words;
    final (title, body, button) = switch (_step) {
      IntroStep.hello => (words.helloTitle, words.helloBody, words.start),
      IntroStep.tear when torn => (words.tornTitle, words.tornBody, words.next),
      IntroStep.tear => (words.tearTitle, words.tearBody, words.tearForMe),
      IntroStep.decorate => (words.yoursTitle, words.yoursBody, words.next),
      IntroStep.paper => (
        words.paperTitle,
        words.paperBody,
        words.openCalendar,
      ),
    };
    return FadeTransition(
      opacity: _wordsIn,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            children: [
              Expanded(
                child: _pulled(
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 420),
                    switchInCurve: const Interval(.4, 1, curve: Curves.easeOut),
                    switchOutCurve: const Interval(.6, 1),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, .12),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: _Fitted(
                      key: ValueKey(title),
                      children: [
                        Semantics(
                          header: true,
                          liveRegion: true,
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            style: context.title(34, color: colors.title),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          body,
                          textAlign: TextAlign.center,
                          style: context.plain(
                            16,
                            height: 1.35,
                            color: colors.body,
                            weight: 500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Something to choose from, at the start and at the end.
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: switch (_step) {
                  IntroStep.hello => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: LookShelf(
                      style: _style,
                      day: widget.today,
                      size: 48,
                      ink: colors.title,
                      onChanged: (look) => _choose(_style.inLook(look)),
                    ),
                  ),
                  IntroStep.paper => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: PaperSwatches(
                      kit: kit,
                      color: _style.color,
                      onChanged: (color) =>
                          _choose(_style.copyWith(color: color)),
                    ),
                  ),
                  _ => const SizedBox(width: double.infinity),
                },
              ),
              FilledButton(
                onPressed: _next,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.button,
                  foregroundColor: colors.onButton,
                ),
                child: Text(button),
              ),
              const SizedBox(height: 14),
              Semantics(
                customSemanticsActions: {
                  if (_step != IntroStep.hello)
                    CustomSemanticsAction(label: words.back): _back,
                },
                label: words.partOf(
                  context.language.digits(_step.index + 1),
                  context.language.digits(IntroStep.values.length),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final step in IntroStep.values)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        width: step == _step ? 20 : 7,
                        height: 7,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: ShapeDecoration(
                          color: step == _step
                              ? colors.title
                              : colors.title.withAlpha(0x66),
                          shape: const StadiumBorder(),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lines of text that get smaller when a narrow phone has no room for them.
class _Fitted extends StatelessWidget {
  const _Fitted({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.topCenter,
      child: SizedBox(
        width: constraints.maxWidth,
        child: Column(children: children),
      ),
    ),
  );
}

/// A sideways swipe that leaves some places of the screen to others.
class _SwipeRecognizer extends HorizontalDragGestureRecognizer {
  _SwipeRecognizer(this.isAllowed);

  final bool Function(Offset at) isAllowed;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      isAllowed(event.localPosition) && super.isPointerAllowed(event);
}
