import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/features/decorate/logic/leaf_editor.dart';
import 'package:dayleaf/features/decorate/presentation/widgets/leaf_board.dart';
import 'package:dayleaf/features/decorate/presentation/widgets/tool_panel.dart';
import 'package:dayleaf/features/home/logic/pad_layout.dart';
import 'package:dayleaf/features/leaf/presentation/paper_note.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';
import 'package:dayleaf/looks/desk.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/round_button.dart';

class DecorateScreen extends StatefulWidget {
  const DecorateScreen({super.key, required this.model, required this.day});

  final JournalModel model;
  final DateTime day;

  @override
  State<DecorateScreen> createState() => _DecorateScreenState();
}

class _DecorateScreenState extends State<DecorateScreen> {
  late final _editor = LeafEditor(
    widget.model.piecesOn(widget.day),
    style: widget.model.style,
  );

  @override
  void dispose() {
    _editor.dispose();
    super.dispose();
  }

  void _done() {
    if (_editor.isChanged) {
      unawaited(widget.model.setPieces(widget.day, _editor.pieces));
      HapticFeedback.lightImpact();
    }
    Navigator.pop(context);
  }

  Future<void> _close() async {
    if (_editor.isChanged) {
      final leave = await askOnPaper(
        context,
        icon: CuteIcon.brush,
        title: context.words.leaveTitle,
        body: context.words.leaveBody,
        yes: context.words.leave,
        no: context.words.keepDecorating,
      );
      if (!leave) return;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) unawaited(_close());
    },
    child: Scaffold(
      resizeToAvoidBottomInset: false,
      body: Desk(
        child: ListenableBuilder(
          listenable: Listenable.merge([_editor, widget.model]),
          builder: (context, _) => LayoutBuilder(
            builder: (context, constraints) {
              final safe = MediaQuery.paddingOf(context);
              final layout = PadLayout(
                constraints.biggest,
                top: safe.top + 60,
                bottom: safe.bottom + 86,
                fromRight: context.language.isArabic,
              );
              final keyboard = MediaQuery.viewInsetsOf(context).bottom;
              // The text field sits under the page, so both move up together.
              final needed =
                  layout.below.top + 190 - (constraints.maxHeight - keyboard);
              final lift = keyboard > 0 && needed > 0 ? needed : 0.0;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    top: -lift,
                    left: 0,
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                    child: Stack(
                      children: [
                        Positioned.fromRect(
                          rect: layout.below,
                          child: ToolPanel(
                            editor: _editor,
                            model: widget.model,
                            bottom: safe.bottom,
                          ),
                        ),
                        Positioned.fromRect(
                          rect: layout.leaf,
                          child: LeafBoard(
                            editor: _editor,
                            day: widget.day,
                            style: widget.model.style,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: safe.top + 6,
                    left: 16 + safe.left,
                    right: 16 + safe.right,
                    child: Row(
                      children: [
                        ButtonPill(
                          children: [
                            RoundButton(
                              icon: CuteIcon.close,
                              label: context.words.close,
                              onPressed: _close,
                            ),
                          ],
                        ),
                        const Spacer(),
                        ButtonPill(
                          children: [
                            RoundButton(
                              icon: CuteIcon.undo,
                              label: context.words.undo,
                              onPressed: _editor.canUndo ? _editor.undo : null,
                            ),
                            RoundButton(
                              icon: CuteIcon.redo,
                              label: context.words.redo,
                              onPressed: _editor.canRedo ? _editor.redo : null,
                            ),
                            RoundButton(
                              icon: CuteIcon.check,
                              label: context.words.savePage,
                              onPressed: _done,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}
