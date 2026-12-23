import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/decorate/logic/leaf_editor.dart';
import 'package:dayleaf/features/decorate/presentation/widgets/color_row.dart';
import 'package:dayleaf/features/decorate/presentation/widgets/piece_lists.dart';
import 'package:dayleaf/features/decorate/presentation/widgets/text_tool.dart';
import 'package:dayleaf/features/planner/logic/journal_model.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/language.dart';

class ToolPanel extends StatelessWidget {
  const ToolPanel({
    super.key,
    required this.editor,
    required this.model,
    required this.bottom,
  });

  final LeafEditor editor;
  final JournalModel model;
  final double bottom;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _Tabs(tool: editor.tool, onChanged: (tool) => editor.tool = tool),
      const SizedBox(height: 14),
      Expanded(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          layoutBuilder: (child, others) => Stack(
            alignment: Alignment.topCenter,
            children: [...others, ?child],
          ),
          child: KeyedSubtree(
            key: ValueKey(editor.tool),
            child: switch (editor.tool) {
              DecorateTool.text => TextTool(editor: editor, bottom: bottom),
              DecorateTool.stickers => StickerList(
                editor: editor,
                model: model,
                bottom: bottom,
              ),
              DecorateTool.washi => TapeList(
                editor: editor,
                model: model,
                bottom: bottom,
              ),
              DecorateTool.draw => _Brushes(editor),
            },
          ),
        ),
      ),
    ],
  );
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.tool, required this.onChanged});

  final DecorateTool tool;
  final ValueChanged<DecorateTool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: 340),
    height: 60,
    padding: const EdgeInsets.all(4),
    decoration: ShapeDecoration(
      color: context.colors.card,
      shape: context.kit.shape(1.4),
    ),
    child: Row(
      children: [
        for (final item in DecorateTool.values)
          Expanded(
            child: Semantics(
              button: true,
              selected: item == tool,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(item),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    color: item == tool
                        ? context.colors.picked
                        : context.colors.card,
                    shape: context.kit.pickedShape(1.4),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CuteIconView(item.icon, size: 25),
                      Text(
                        context.words.toolName(item.name),
                        style: context.plain(
                          11.5,
                          height: 1.25,
                          color: item == tool
                              ? context.colors.onPicked
                              : context.colors.soft,
                          weight: 700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Brushes extends StatelessWidget {
  const _Brushes(this.editor);

  final LeafEditor editor;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      PanelHint(context.words.drawHint),
      const SizedBox(height: 12),
      ColorRow(
        selected: editor.erasing ? null : editor.inkColor,
        onChanged: (color) => editor.setBrush(color: color, erase: false),
      ),
      const SizedBox(height: 14),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final (width, label) in [
            (3.0, 'thin'),
            (5.0, 'medium'),
            (10.0, 'thick'),
          ])
            Semantics(
              button: true,
              selected: !editor.erasing && editor.inkWidth == width,
              label: context.words.brushName(label),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => editor.setBrush(width: width, erase: false),
                child: Container(
                  width: 46,
                  height: 46,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: !editor.erasing && editor.inkWidth == width
                        ? context.colors.card
                        : null,
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    width: width * 1.8,
                    height: width * 1.8,
                    decoration: BoxDecoration(
                      color: context.colors.ink,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(width: 12),
          ChoiceChip(
            label: Text(context.words.eraser),
            selected: editor.erasing,
            onSelected: (value) => editor.setBrush(erase: value),
            backgroundColor: context.colors.card,
            selectedColor: context.colors.chosen,
            side: BorderSide.none,
            shape: context.kit.pickedShape(),
          ),
        ],
      ),
    ],
  );
}

class PanelHint extends StatelessWidget {
  const PanelHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: context.plain(13, color: context.colors.soft, weight: 500),
  );
}
