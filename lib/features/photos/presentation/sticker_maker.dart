import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/leaf/presentation/paper_note.dart';
import 'package:dayleaf/features/photos/data/photo_art.dart';
import 'package:dayleaf/features/photos/data/photo_desk.dart';
import 'package:dayleaf/features/photos/logic/keep_art.dart';
import 'package:dayleaf/features/photos/logic/sticker_press.dart';
import 'package:dayleaf/looks/desk.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/round_button.dart';

/// Prints a picture in every finish and lets the user choose one.
class StickerMaker extends StatefulWidget {
  const StickerMaker({
    super.key,
    required this.desk,
    required this.picture,
    required this.isCutOut,
  });

  final PhotoDesk desk;
  final ui.Image picture;
  final bool isCutOut;

  @override
  State<StickerMaker> createState() => _StickerMakerState();
}

class _StickerMakerState extends State<StickerMaker> {
  final _pages = PageController(viewportFraction: .74);
  List<ui.Image>? _stickers;
  int _finish = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_print());
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _print() async {
    final stickers = await Future.wait([
      for (final finish in StickerFinish.values)
        pressSticker(widget.picture, finish, isCutOut: widget.isCutOut),
    ]);
    if (mounted) setState(() => _stickers = stickers);
  }

  Future<void> _create() async {
    setState(() => _saving = true);
    try {
      final art = await keepArt(
        widget.desk,
        PhotoArtKind.sticker,
        _stickers![_finish],
      );
      if (mounted) Navigator.pop(context, art);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      tellOnPaper(context, context.words.stickerNotSaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stickers = _stickers;
    return Scaffold(
      body: Desk(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                child: SizedBox(
                  height: 48,
                  child: NavigationToolbar(
                    leading: ButtonPill(
                      children: [
                        RoundButton(
                          icon: CuteIcon.back,
                          label: context.words.back,
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    middle: Text(
                      context.words.yourSticker,
                      style: context.title(22),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  child: stickers == null
                      ? const SizedBox.expand()
                      : _choosing(stickers),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: FilledButton(
                    onPressed: stickers == null || _saving ? null : _create,
                    child: Text(context.words.createSticker),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _choosing(List<ui.Image> stickers) => Column(
    key: const ValueKey('choosing'),
    children: [
      Expanded(
        child: PageView.builder(
          controller: _pages,
          itemCount: stickers.length,
          onPageChanged: (page) {
            HapticFeedback.selectionClick();
            setState(() => _finish = page);
          },
          itemBuilder: (context, i) => AnimatedScale(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutBack,
            scale: i == _finish ? 1 : .72,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: i == _finish ? 1 : .4,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Center(
                  child: RawImage(
                    image: stickers[i],
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      Text(
        context.words.finishName(StickerFinish.values[_finish].name),
        style: context.title(26),
      ),
      const SizedBox(height: 10),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < stickers.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: i == _finish ? 18 : 7,
              height: 7,
              margin: const EdgeInsets.all(3),
              decoration: ShapeDecoration(
                color: i == _finish ? context.colors.ink : context.colors.faint,
                shape: const StadiumBorder(),
              ),
            ),
        ],
      ),
      const SizedBox(height: 10),
    ],
  );
}
