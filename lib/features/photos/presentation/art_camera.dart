import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/photos/data/photo_art.dart';
import 'package:dayleaf/features/photos/data/photo_desk.dart';
import 'package:dayleaf/features/photos/logic/keep_art.dart';
import 'package:dayleaf/features/photos/logic/photo_shelf.dart';
import 'package:dayleaf/features/photos/logic/sticker_press.dart';
import 'package:dayleaf/features/photos/logic/tape_frame.dart';
import 'package:dayleaf/features/photos/presentation/sticker_maker.dart';
import 'package:dayleaf/features/photos/presentation/widgets/camera_colors.dart';
import 'package:dayleaf/features/photos/presentation/widgets/subject_frame.dart';
import 'package:dayleaf/features/photos/presentation/widgets/tape_cutter.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/round_button.dart';

/// The app's own camera. For a sticker it has a frame to hold the subject in;
/// for a tape, the tape cutter lies over the live picture.
class ArtCamera extends StatefulWidget {
  const ArtCamera({super.key, required this.desk, required this.kind});

  final PhotoDesk desk;
  final PhotoArtKind kind;

  @override
  State<ArtCamera> createState() => _ArtCameraState();
}

class _ArtCameraState extends State<ArtCamera> with TickerProviderStateMixin {
  /// The edge around the subject, or the tape on its way out.
  late final _show = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  late final _edge = CurvedAnimation(parent: _show, curve: Curves.easeOutBack);
  late final _slide = CurvedAnimation(
    parent: _show,
    curve: Curves.easeInOutCubic,
  );

  LiveView? _live;
  bool _front = false;

  /// Only the phone's own camera app can take photos here.
  bool _outside = false;

  Uint8List? _bytes;
  ui.Image? _photo;
  bool _fromLibrary = false;

  ui.Image? _subject;
  Rect _subjectPart = Rect.zero;
  ui.Image? _tape;

  bool _busy = false;
  bool _cutting = false;

  /// Something to tell. With a photo, it is about cutting that photo.
  String? _problem;

  Size _screen = Size.zero;
  Rect _pictureArea = Rect.zero;
  Rect _visible = Rect.zero;
  TapeFrame? _frame;
  TapeFrame _start = const TapeFrame(Offset.zero, 100);
  Offset _from = Offset.zero;

  bool get _isTape => widget.kind == PhotoArtKind.washi;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  @override
  void dispose() {
    unawaited(widget.desk.closeCamera());
    _edge.dispose();
    _slide.dispose();
    _show.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    try {
      final live = await widget.desk.openCamera(front: _front);
      if (!mounted) {
        await widget.desk.closeCamera();
        return;
      }
      setState(() => _live = live);
    } on NoLiveCamera {
      if (mounted) setState(() => _outside = true);
    } on PhotoProblem catch (problem) {
      if (mounted) {
        setState(() {
          _live = null;
          _problem = _inWords(problem);
        });
      }
    }
  }

  Future<void> _turn() async {
    try {
      final live = await widget.desk.turnCamera();
      if (mounted && _live != null) setState(() => _live = live);
    } on Exception {
      // The picture stays as it was.
    }
  }

  Future<void> _flip() async {
    _front = !_front;
    await _open();
  }

  /// Back to the live picture, or to the start when there is none.
  void _again() {
    _show.reset();
    setState(() {
      _photo = null;
      _bytes = null;
      _subject = null;
      _tape = null;
      _problem = null;
      _busy = false;
      _cutting = false;
      _fromLibrary = false;
    });
    if (_live == null && !_outside) unawaited(_open());
  }

  Future<void> _shoot() async {
    if (_busy) return;
    setState(() => _busy = true);
    unawaited(HapticFeedback.mediumImpact());
    try {
      final bytes = _photo == null ? await widget.desk.takePhoto() : _bytes!;
      final photo = _photo ?? await decodePhoto(bytes);
      if (!mounted) return;
      setState(() {
        _bytes = bytes;
        _photo = photo;
      });
      await (_isTape ? _makeTape() : _findSubject());
    } on PhotoProblem catch (problem) {
      if (mounted) _tell(_inWords(problem));
    } catch (_) {
      if (mounted) _tell(context.words.didNotWork);
    }
  }

  String _inWords(PhotoProblem problem) => [
    context.words.photoTrouble(problem.trouble.name),
    ?problem.detail,
  ].join('\n');

  void _tell(String problem) {
    if (!mounted) return;
    setState(() {
      _problem = problem;
      _busy = false;
      _cutting = false;
    });
  }

  Future<void> _pick(PhotoFrom from) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final bytes = await widget.desk.pick(from);
      if (!mounted) return;
      if (bytes == null) {
        setState(() => _busy = false);
        return;
      }
      final photo = await decodePhoto(bytes);
      if (!mounted) return;
      setState(() {
        _bytes = bytes;
        _photo = photo;
        _fromLibrary = true;
        _problem = null;
        _busy = !_isTape;
      });
      if (!_isTape) await _findSubject();
    } on PhotoProblem catch (problem) {
      if (mounted) _tell(_inWords(problem));
    } catch (_) {
      if (mounted) {
        _tell(context.words.photoTrouble(PhotoTrouble.notOpened.name));
      }
    }
  }

  Future<void> _findSubject() async {
    setState(() => _cutting = true);
    // The screen has to know where the photo lies first.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final aim = subjectFrame(_screen);
    final found = await widget.desk.cutOut(
      _bytes!,
      near: _fromLibrary
          ? null
          : Rect.fromLTWH(
              (aim.left - _pictureArea.left) / _pictureArea.width,
              (aim.top - _pictureArea.top) / _pictureArea.height,
              aim.width / _pictureArea.width,
              aim.height / _pictureArea.height,
            ),
    );
    if (found == null) {
      if (mounted) _tell(context.words.nothingStandsOut);
      return;
    }
    final subject = await decodePhoto(found.png);
    if (!mounted) return;
    setState(() {
      _subject = subject;
      _subjectPart = found.area;
      _cutting = false;
    });
    unawaited(HapticFeedback.lightImpact());
    await _play();
    await Future<void>.delayed(const Duration(milliseconds: 420));
    if (mounted) await _choose(subject, isCutOut: true);
  }

  Future<void> _choose(ui.Image picture, {required bool isCutOut}) async {
    unawaited(widget.desk.closeCamera());
    _live = null;
    final art = await Navigator.of(context).push(
      MaterialPageRoute<PhotoArt>(
        builder: (_) => StickerMaker(
          desk: widget.desk,
          picture: picture,
          isCutOut: isCutOut,
        ),
      ),
    );
    if (!mounted) return;
    art == null ? _again() : Navigator.pop(context, art);
  }

  Future<void> _makeTape() async {
    final frame = _frame!;
    // A photo has the shape of the live picture, so it lies in the same place.
    final tape = await cutTape(
      _photo!,
      photoArea: _pictureArea,
      center: frame.center,
      width: frame.width,
      angle: frame.angle,
    );
    final art = await keepArt(widget.desk, PhotoArtKind.washi, tape);
    if (!mounted) return;
    setState(() => _tape = tape);
    await _play();
    await Future<void>.delayed(const Duration(milliseconds: 160));
    if (mounted) Navigator.pop(context, art);
  }

  Future<void> _play() async {
    if (MediaQuery.disableAnimationsOf(context)) {
      _show.value = 1;
    } else {
      await _show.forward(from: 0);
    }
  }

  void _fit(Size screen) {
    if (_screen != Size.zero && screen != _screen) {
      if (_live != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _turn());
      }
    }
    final photo = _photo;
    final size = photo != null
        ? Size(photo.width.toDouble(), photo.height.toDouble())
        : _live?.size ?? screen;
    // A whole library photo shows when its subject is looked for.
    final area = _fromLibrary && !_isTape
        ? _containRect(size, screen)
        : coverRect(size, screen);
    if (screen == _screen && area == _pictureArea) return;
    final turned = screen != _screen;
    _screen = screen;
    _pictureArea = area;
    _visible = area.intersect(Offset.zero & screen);
    final old = turned ? null : _frame;
    _frame =
        (old ??
                TapeFrame(
                  Offset(screen.width / 2, screen.height * .44),
                  _visible.shortestSide * .66,
                ))
            .changed(_visible);
  }

  static Rect _containRect(Size photo, Size screen) {
    final scale = min(screen.width / photo.width, screen.height / photo.height);
    return Rect.fromCenter(
      center: screen.center(Offset.zero),
      width: photo.width * scale,
      height: photo.height * scale,
    );
  }

  Rect get _subjectArea => Rect.fromLTWH(
    _pictureArea.left + _subjectPart.left * _pictureArea.width,
    _pictureArea.top + _subjectPart.top * _pictureArea.height,
    _subjectPart.width * _pictureArea.width,
    _subjectPart.height * _pictureArea.height,
  );

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      backgroundColor: cameraDark,
      body: LayoutBuilder(
        builder: (context, constraints) {
          _fit(constraints.biggest);
          final safe = MediaQuery.paddingOf(context);
          final hasPicture = _photo != null || _live != null;
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              if (_photo case final photo?)
                Positioned.fromRect(
                  rect: _pictureArea,
                  child: RawImage(
                    image: photo,
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.medium,
                  ),
                )
              else if (_live case final live?)
                Positioned.fromRect(
                  rect: _pictureArea,
                  child: Texture(textureId: live.texture),
                ),
              if (hasPicture) Positioned.fill(child: _overPicture()),
              if (_cutting)
                const Center(
                  child: SizedBox.square(
                    dimension: 34,
                    child: CircularProgressIndicator(
                      color: cameraLight,
                      strokeWidth: 3,
                    ),
                  ),
                ),
              Positioned(
                top: safe.top + 6,
                left: 16 + safe.left,
                child: ButtonPill(
                  children: [
                    RoundButton(
                      icon: CuteIcon.close,
                      label: context.words.close,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 24 + safe.left,
                right: 24 + safe.right,
                bottom: safe.bottom + 18,
                child: _problem != null || _outside && _photo == null
                    ? _question()
                    : _controls(),
              ),
            ],
          );
        },
      ),
    ),
  );

  Widget _overPicture() {
    if (_isTape) {
      return Semantics(
        label: context.words.tapeCutter,
        child: GestureDetector(
          onScaleStart: (details) {
            _start = _frame!;
            _from = details.localFocalPoint;
          },
          onScaleUpdate: (details) {
            if (_busy) return;
            setState(
              () => _frame = _start.changed(
                _visible,
                move: details.localFocalPoint - _from,
                scale: details.scale,
                turn: details.rotation,
              ),
            );
          },
          child: CustomPaint(
            painter: TapeCutterPainter(
              _frame!,
              tape: _tape,
              slide: _slide,
              icons: context.kit.icons,
            ),
          ),
        ),
      );
    }
    if (_subject case final subject?) {
      return CustomPaint(
        painter: SubjectEdgePainter(subject, _subjectArea, _edge),
      );
    }
    return _fromLibrary
        ? const SizedBox()
        : const CustomPaint(painter: SubjectFramePainter());
  }

  Widget _controls() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _Note(
        _cutting
            ? context.words.cuttingOut
            : _isTape
            ? context.words.tapeCameraHint
            : context.words.stickerCameraHint,
      ),
      const SizedBox(height: 16),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ButtonPill(
            children: [
              RoundButton(
                icon: CuteIcon.photo,
                label: context.words.choosePhoto,
                onPressed: _busy ? null : () => _pick(PhotoFrom.library),
              ),
            ],
          ),
          const SizedBox(width: 34),
          _Shutter(
            label: _isTape ? context.words.takeTape : context.words.takePhoto,
            onPressed: _busy || (_live == null && _photo == null)
                ? null
                : _shoot,
          ),
          const SizedBox(width: 34),
          ButtonPill(
            children: [
              if (_photo != null)
                RoundButton(
                  icon: CuteIcon.camera,
                  label: context.words.backToCamera,
                  onPressed: _busy ? null : _again,
                )
              else
                RoundButton(
                  icon: CuteIcon.swap,
                  label: context.words.turnCamera,
                  onPressed: _busy || _live == null ? null : _flip,
                ),
            ],
          ),
        ],
      ),
    ],
  );

  /// What went wrong, and the ways on from there.
  Widget _question() {
    final photo = _photo;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.card,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _problem ??
                      (_isTape
                          ? context.words.findPattern
                          : context.words.findSubject),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                if (photo != null || _live != null)
                  FilledButton(
                    onPressed: _again,
                    child: Text(context.words.tryAgain),
                  )
                else if (_outside)
                  FilledButton(
                    onPressed: _busy ? null : () => _pick(PhotoFrom.camera),
                    child: Text(context.words.takePhoto),
                  ),
                if (photo != null && !_isTape)
                  TextButton(
                    onPressed: () => _choose(photo, isCutOut: false),
                    child: Text(context.words.useWholePhoto),
                  )
                else
                  TextButton(
                    onPressed: _busy ? null : () => _pick(PhotoFrom.library),
                    child: Text(context.words.choosePhoto),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const ShapeDecoration(
      color: Color(0xCC1D2A24),
      shape: StadiumBorder(),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: context.plain(13, color: cameraLight, weight: 600),
      ),
    ),
  );
}

class _Shutter extends StatelessWidget {
  const _Shutter({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Semantics(
      button: true,
      enabled: onPressed != null,
      child: GestureDetector(
        onTap: onPressed,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 160),
          opacity: onPressed == null ? .45 : 1,
          child: Container(
            width: 74,
            height: 74,
            padding: const EdgeInsets.all(5),
            decoration: ShapeDecoration(
              shape: CircleBorder(
                side: BorderSide(
                  color: cameraLight.withValues(alpha: .95),
                  width: 4,
                ),
              ),
            ),
            child: const DecoratedBox(
              decoration: ShapeDecoration(
                color: cameraLight,
                shape: CircleBorder(),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
