import 'dart:async';

import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/customize/presentation/language_note.dart';
import 'package:dayleaf/features/customize/presentation/layout_step.dart';
import 'package:dayleaf/features/customize/presentation/look_step.dart';
import 'package:dayleaf/features/customize/presentation/tray_step.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';
import 'package:dayleaf/looks/desk.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/date_words.dart';
import 'package:dayleaf/shared/history.dart';
import 'package:dayleaf/shared/language.dart';
import 'package:dayleaf/shared/round_button.dart';

/// Four steps that change how every page looks: the calendar, its colour, its
/// paper and the layout. All of it is worn here at once, and kept with Save.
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
  late final _history = History(widget.model.style);
  _Step _step = _Step.values.first;

  LeafStyle get _style => _history.value.inLanguage(context.language);

  void _change(LeafStyle style) => setState(() => _history.push(style));

  void _go(int way) => setState(() => _step = _Step.values[_step.index + way]);

  void _save() {
    unawaited(widget.model.setStyle(_style));
    Navigator.pop(context);
  }

  Future<void> _askForLanguage(BuildContext context) async {
    final language = await askForLanguage(context);
    if (language != null) await widget.model.chooseLanguage(language);
  }

  bool get _isFirst => _step == _Step.values.first;
  bool get _isLast => _step == _Step.values.last;

  void _back() => _isFirst ? Navigator.pop(context) : _go(-1);

  @override
  Widget build(BuildContext context) => Dressed(
    look: _style.look,
    child: Builder(builder: _build),
  );

  Widget _build(BuildContext context) {
    final words = context.words;
    return PopScope(
      canPop: _isFirst,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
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
                            icon: _isFirst ? CuteIcon.close : CuteIcon.back,
                            label: _isFirst ? words.close : words.stepBefore,
                            onPressed: _back,
                          ),
                        ],
                      ),
                      middle: Text(switch (_step) {
                        _Step.calendar => words.calendar,
                        _Step.colour => words.colour,
                        _Step.paper => words.paper,
                        _Step.layout => words.layout,
                      }, style: context.title(22)),
                      trailing: switch (_step) {
                        _Step.calendar => ButtonPill(
                          children: [
                            RoundButton(
                              icon: CuteIcon.language,
                              label: words.language,
                              onPressed: () => _askForLanguage(context),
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
                        ),
                        _Step.layout => ButtonPill(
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
                        _ => null,
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    child: switch (_step) {
                      _Step.calendar => LookStep(
                        key: const ValueKey('calendar'),
                        model: widget.model,
                        day: widget.day,
                        style: _style,
                        onChanged: (look) => _change(_style.inLook(look)),
                      ),
                      _Step.colour => TrayStep(
                        key: const ValueKey('colour'),
                        look: _style.look,
                        name: words.colour,
                        count: LeafColor.values.length,
                        index: _style.color.index,
                        labelOf: (i) => words.colorName(
                          _style.kit.sheet(LeafColor.values[i]).name,
                        ),
                        styleOf: (i) => (LeafColor.values[i], _style.paper),
                        version: (_style.paper, context.language),
                        onChanged: (i) => _change(
                          _style.copyWith(color: LeafColor.values[i]),
                        ),
                      ),
                      _Step.paper => TrayStep(
                        key: const ValueKey('paper'),
                        look: _style.look,
                        name: words.paper,
                        count: LeafPaper.values.length,
                        index: _style.paper.index,
                        labelOf: (i) => words.paperName(
                          _style.kit.nameOf(LeafPaper.values[i]),
                        ),
                        styleOf: (i) => (_style.color, LeafPaper.values[i]),
                        version: (_style.color, context.language),
                        onChanged: (i) => _change(
                          _style.copyWith(paper: LeafPaper.values[i]),
                        ),
                      ),
                      _Step.layout => LayoutStep(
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
                            context.language.digits(_step.index + 1),
                            context.language.digits(_Step.values.length),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (final step in _Step.values)
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 240),
                                  width: 26,
                                  height: 4,
                                  margin: const EdgeInsets.all(4),
                                  decoration: ShapeDecoration(
                                    color: step.index <= _step.index
                                        ? context.colors.ink
                                        : context.colors.faint,
                                    shape: const StadiumBorder(),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _isLast
                            ? FilledButton(
                                onPressed: _save,
                                child: Text(words.save),
                              )
                            : _nextOrSave(context),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// As soon as something is different it can be kept, without the other steps.
  Widget _nextOrSave(BuildContext context) => Row(
    children: [
      AnimatedSize(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
        child: !_history.canUndo
            ? const SizedBox(height: 52)
            : Padding(
                padding: const EdgeInsetsDirectional.only(end: 10),
                child: FilledButton(
                  onPressed: _save,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(112, 52),
                    backgroundColor: context.colors.card,
                    foregroundColor: context.colors.ink,
                  ),
                  child: Text(context.words.save),
                ),
              ),
      ),
      Expanded(
        child: FilledButton(
          onPressed: () => _go(1),
          child: Text(context.words.next),
        ),
      ),
    ],
  );
}

enum _Step { calendar, colour, paper, layout }
