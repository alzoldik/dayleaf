import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/decorate/logic/leaf_editor.dart';
import 'package:dayleaf/features/decorate/presentation/widgets/color_row.dart';
import 'package:dayleaf/features/leaf/art/writing.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/shared/language.dart';

/// Writes on the page, letter by letter, or changes the words that are selected
/// on it.
class TextTool extends StatefulWidget {
  const TextTool({super.key, required this.editor, required this.bottom});

  final LeafEditor editor;
  final double bottom;

  @override
  State<TextTool> createState() => _TextToolState();
}

class _TextToolState extends State<TextTool> {
  final _text = TextEditingController();

  /// Where words were that lost their last letter, for the next ones.
  Placement? _lastPlace;

  LeafEditor get _editor => widget.editor;
  TextPiece get _look => _editor.lettering;

  TextPiece? get _piece => switch (_editor.selected) {
    final TextPiece piece => piece,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    _follow();
    _editor.addListener(_follow);
    _text.addListener(_write);
  }

  @override
  void dispose() {
    _editor.removeListener(_follow);
    _text.dispose();
    super.dispose();
  }

  bool _isWriting = false;
  int? _shown;

  /// Takes over the words that were picked on the page.
  void _follow() {
    if (_isWriting) return;
    final piece = _piece;
    final index = piece == null ? null : _editor.selectedIndex;
    if (piece != null) _editor.lettering = piece;
    if (index == _shown && (piece?.text ?? _text.text) == _text.text) return;
    _shown = index;
    _lastPlace = null;
    _isWriting = true;
    _text.text = piece?.text ?? '';
    _isWriting = false;
  }

  void _write() {
    setState(() {});
    final piece = _piece;
    if (_isWriting || (piece?.text ?? '') == _text.text) return;
    // Spaces alone are nothing yet.
    final text = _text.text.trim().isEmpty ? '' : _text.text;
    _isWriting = true;
    if (piece != null && text.isEmpty) _lastPlace = piece.place;
    _editor.write(
      _look.copyWith(
        text: text,
        place: piece?.place ?? _lastPlace ?? Placement(_freeSpot, angle: -.05),
      ),
    );
    _shown = _piece == null ? null : _editor.selectedIndex;
    _isWriting = false;
  }

  /// The first words go under the date, where a line has the most room.
  Offset get _freeSpot => _editor.pieces.any((piece) => piece is TextPiece)
      ? spotFor(_editor.pieces.length)
      : Offset(context.language.isArabic ? 140 : 200, 262);

  void _setLook(TextPiece look) {
    HapticFeedback.selectionClick();
    setState(() => _editor.lettering = look);
    if (_piece case final piece?) {
      _editor.replaceSelected(
        look.copyWith(text: piece.text, place: piece.place),
      );
    }
  }

  /// The look with a colour around it that stands out: it stays when it was
  /// chosen for this look already.
  TextPiece _with(TextLook look) => _look.copyWith(
    look: look,
    edge: switch (look) {
      _ when look == _look.look => _look.edge,
      // Yellow, but not under letters that are yellow or white.
      TextLook.tape when const {0xFFF2C230, 0xFFFFFFFF}.contains(_look.color) =>
        0xFF2A4470,
      TextLook.tape => 0xFFF2C230,
      TextLook.outline when _look.color != 0xFF1D2A24 => 0xFF1D2A24,
      TextLook.outline => 0xFFF2C230,
      _ when _look.color == 0xFFFFFFFF => 0xFF1D2A24,
      _ => 0xFFFFFFFF,
    },
  );

  @override
  Widget build(BuildContext context) {
    final words = context.words;
    // What the choices are shown with: the words themselves.
    final sample = _text.text.trim().isEmpty
        ? (context.language.isArabic ? 'أهلاً' : 'Hello')
        : _text.text.trim();
    final short = sample.characters.length > 12
        ? '${sample.characters.take(11)}…'
        : sample;
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: widget.bottom + 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _text,
                  maxLength: 24,
                  textCapitalization: TextCapitalization.sentences,
                  onSubmitted: (_) => _editor.letGo(),
                  textDirection: Language.ofText(_text.text)?.direction,
                  decoration: InputDecoration(
                    hintText: words.writeSomething,
                    hintTextDirection: context.language.direction,
                    counterText: '',
                    fillColor: context.colors.card,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _piece == null
                    ? null
                    : () {
                        FocusScope.of(context).unfocus();
                        _editor.letGo();
                      },
                style: FilledButton.styleFrom(minimumSize: const Size(84, 50)),
                child: Text(words.doneWriting),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _choices([
            for (final letters in context.kit.hands)
              _Choice(
                label: words.lettersName(letters.name),
                piece: _look.copyWith(
                  text: short,
                  letters: letters,
                  look: TextLook.plain,
                  color: context.colors.ink.toARGB32(),
                ),
                isOn: letters == _look.letters,
                onTap: () => _setLook(_look.copyWith(letters: letters)),
              ),
          ]),
          const SizedBox(height: 6),
          _choices([
            for (final look in TextLook.values)
              _Choice(
                label: words.lookName(look.name),
                piece: _with(look).copyWith(text: short),
                isOn: look == _look.look,
                onTap: () => _setLook(_with(look)),
              ),
          ]),
          const SizedBox(height: 6),
          _colors(
            words.lettersColour,
            _look.color,
            (color) => _setLook(_look.copyWith(color: color)),
          ),
          if (_look.look != TextLook.plain)
            _colors(
              words.edgeColour(_look.look.name),
              _look.edge,
              (color) => _setLook(_look.copyWith(edge: color)),
            ),
          if (_look.look == TextLook.outline) _widths(),
        ],
      ),
    );
  }

  Widget _choices(List<Widget> children) => SizedBox(
    height: 48,
    child: Row(
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(child: child),
        ],
      ],
    ),
  );

  Widget _colors(String label, int selected, ValueChanged<int> onChanged) =>
      Row(
        children: [
          SizedBox(
            width: 50,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                label,
                style: context.plain(
                  12.5,
                  color: context.colors.soft,
                  weight: 700,
                ),
              ),
            ),
          ),
          Expanded(
            child: ColorRow(selected: selected, onChanged: onChanged),
          ),
        ],
      );

  /// How thick the outline is.
  Widget _widths() => Row(
    children: [
      const SizedBox(width: 50),
      for (final (width, name) in [
        (1.5, 'thin'),
        (3.0, 'medium'),
        (5.0, 'thick'),
      ])
        Semantics(
          button: true,
          selected: _look.edgeWidth == width,
          label: context.words.brushName(name),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _setLook(_look.copyWith(edgeWidth: width)),
            child: Container(
              width: 58,
              height: 40,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: _look.edgeWidth == width ? context.colors.card : null,
                shape: context.kit.pickedShape(),
              ),
              child: Container(
                width: 30,
                height: width * 1.6,
                decoration: ShapeDecoration(
                  color: context.colors.ink,
                  shape: const StadiumBorder(),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

/// The user's words in one of the hands or looks.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.piece,
    required this.isOn,
    required this.onTap,
  });

  final String label;
  final TextPiece piece;
  final bool isOn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: isOn,
    label: label,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: isOn ? context.colors.chosen : context.colors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: context.colors.cloth.withAlpha(isOn ? 0xFF : 0),
            width: 1.6,
          ),
        ),
        child: CustomPaint(
          painter: _ChoicePainter(
            piece,
            isOn ? context.colors.chosen : context.colors.card,
          ),
          size: Size.infinite,
        ),
      ),
    ),
  );
}

class _ChoicePainter extends CustomPainter {
  const _ChoicePainter(this.piece, this.card);

  final TextPiece piece;
  final Color card;

  @override
  void paint(Canvas canvas, Size size) {
    final words = writingSize(piece);
    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(
        [
          (size.width - 12) / words.width,
          (size.height - 14) / words.height,
          .72,
        ].reduce(min),
      );
    paintWriting(canvas, piece, on: card);
  }

  @override
  bool shouldRepaint(_ChoicePainter old) =>
      old.piece != piece || old.card != card;
}
