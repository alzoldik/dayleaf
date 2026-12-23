import 'dart:async';

import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/customize/presentation/language_note.dart';
import 'package:dayleaf/features/customize/presentation/layout_step.dart';
import 'package:dayleaf/features/customize/presentation/tray_step.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/date_words.dart';
import 'package:dayleaf/shared/history.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/round_button.dart';

/// Three steps that change how every page looks: colour, paper and layout.
class CustomizeScreen extends StatefulWidget {
  const CustomizeScreen({
    super.key,
    required this.model,
    required this.day,
    required this.onIntro,
  });

  final JournalModel model;
  final DateTime day;

  /// Shows the introduction again.
  final VoidCallback onIntro;

  @override
  State<CustomizeScreen> createState() => _CustomizeScreenState();
}

class _CustomizeScreenState extends State<CustomizeScreen> {
  static const _steps = 3;

  late final _history = History(widget.model.style);
  int _step = 0;

  LeafStyle get _style => _history.value.inLanguage(context.language);

  void _change(LeafStyle style) => setState(() => _history.push(style));

  void _next() {
    if (_step < _steps - 1) return setState(() => _step++);
    unawaited(widget.model.setStyle(_style));
    Navigator.pop(context);
  }

  Future<void> _askForLanguage() async {
    final language = await askForLanguage(context);
    if (language != null) await widget.model.chooseLanguage(language);
  }

  void _back() => _step == 0 ? Navigator.pop(context) : setState(() => _step--);

  @override
  Widget build(BuildContext context) {
    final layout = _step == 2;
    final words = context.words;
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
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
                          icon: _step == 0 ? CuteIcon.close : CuteIcon.back,
                          label: _step == 0 ? words.close : words.stepBefore,
                          onPressed: _back,
                        ),
                      ],
                    ),
                    middle: Text(
                      [words.colour, words.paper, words.layout][_step],
                      style: context.title(22),
                    ),
                    trailing: !layout
                        ? _step > 0
                              ? null
                              : ButtonPill(
                                  children: [
                                    RoundButton(
                                      icon: CuteIcon.language,
                                      label: words.language,
                                      onPressed: _askForLanguage,
                                    ),
                                    RoundButton(
                                      icon: CuteIcon.leaf,
                                      label: words.showIntroAgain,
                                      onPressed: () {
                                        Navigator.pop(context);
                                        widget.onIntro();
                                      },
                                    ),
                                  ],
                                )
                        : ButtonPill(
                            children: [
                              RoundButton(
                                icon: CuteIcon.undo,
                                label: words.undo,
                                onPressed: _history.canUndo
                                    ? () => setState(_history.undo)
                                    : null,
                              ),
                              RoundButton(
                                icon: CuteIcon.redo,
                                label: words.redo,
                                onPressed: _history.canRedo
                                    ? () => setState(_history.redo)
                                    : null,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  child: switch (_step) {
                    0 => TrayStep(
                      key: const ValueKey('colour'),
                      name: words.colour,
                      count: LeafColor.values.length,
                      index: _style.color.index,
                      labelOf: (i) => words.colorName(LeafColor.values[i].name),
                      styleOf: (i) => (LeafColor.values[i], _style.paper),
                      version: (_style.paper, context.language),
                      onChanged: (i) =>
                          _change(_style.copyWith(color: LeafColor.values[i])),
                    ),
                    1 => TrayStep(
                      key: const ValueKey('paper'),
                      name: words.paper,
                      count: LeafPaper.values.length,
                      index: _style.paper.index,
                      labelOf: (i) => words.paperName(LeafPaper.values[i].name),
                      styleOf: (i) => (_style.color, LeafPaper.values[i]),
                      version: (_style.color, context.language),
                      onChanged: (i) =>
                          _change(_style.copyWith(paper: LeafPaper.values[i])),
                    ),
                    _ => LayoutStep(
                      key: const ValueKey('layout'),
                      day: widget.day,
                      style: _style,
                      onChanged: _change,
                    ),
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 6, 24, 12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    children: [
                      Semantics(
                        label: words.stepOf(
                          context.language.digits(_step + 1),
                          context.language.digits(_steps),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < _steps; i++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 240),
                                width: 26,
                                height: 4,
                                margin: const EdgeInsets.all(4),
                                decoration: ShapeDecoration(
                                  color: i <= _step
                                      ? AppColors.ink
                                      : const Color(0xFFC6CFC1),
                                  shape: const StadiumBorder(),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _next,
                        child: Text(layout ? words.save : words.next),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
