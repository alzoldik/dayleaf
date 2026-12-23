import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'package:dayleaf/features/decorate/logic/grip.dart';
import 'package:dayleaf/features/leaf/leaf_painter.dart';
import 'package:dayleaf/features/planner/data/leaf_piece.dart';
import 'package:dayleaf/features/planner/data/leaf_style.dart';
import 'package:dayleaf/shared/cute_icon.dart';
import 'package:dayleaf/shared/history.dart';

enum DecorateTool {
  text(CuteIcon.text),
  stickers(CuteIcon.sticker),
  washi(CuteIcon.washi),
  draw(CuteIcon.pencil);

  const DecorateTool(this.icon);

  final CuteIcon icon;
}

enum _Touch { none, move, grip, tape, stroke, erase, ignored }

/// The pieces of one page while they are being changed. Each touch, from the
/// first finger down to the last one up, is one step to undo.
class LeafEditor extends ChangeNotifier {
  /// Starts with the tape, the pen and the letters of the calendar.
  LeafEditor(List<LeafPiece> pieces, {LeafStyle style = const LeafStyle()})
    : _history = History(pieces),
      _pieces = pieces,
      _start = pieces,
      washi = style.kit.tapes.first.name,
      inkColor = style.kit.penColor,
      lettering = TextPiece(
        text: '',
        place: const Placement(Offset.zero),
        letters: style.kit.hands.first,
        color: style.kit.penColor,
      );

  static const gripReach = 20.0;

  final History<List<LeafPiece>> _history;
  List<LeafPiece> _pieces;

  /// The pieces as they are now, in the middle of a touch too.
  List<LeafPiece> get pieces => _pieces;
  bool get canUndo => _history.canUndo || _isWriting;
  bool get canRedo => _history.canRedo;
  bool get isChanged => !identical(_pieces, _start);
  final List<LeafPiece> _start;

  DecorateTool _tool = DecorateTool.stickers;
  DecorateTool get tool => _tool;
  set tool(DecorateTool tool) {
    _commit();
    _tool = tool;
    if (tool == DecorateTool.draw) _selected = null;
    notifyListeners();
  }

  String washi;
  int inkColor;
  double inkWidth = 5;
  bool erasing = false;

  int? _selected;
  int? get selectedIndex => _selected;
  PlacedPiece? get selected => switch (_selected) {
    final int index => _pieces[index] as PlacedPiece,
    null => null,
  };

  bool get isHolding => _touch != _Touch.none;

  _Touch _touch = _Touch.none;
  Offset _from = Offset.zero;
  PlacedPiece? _origin;

  /// Takes a tape from the list: the selected tape changes its pattern, and
  /// without one a new tape goes on the page.
  void pickWashi(String name) {
    washi = name;
    final piece = selected;
    if (piece is TapePiece) {
      if (piece.washi == name) return;
      return replaceSelected(
        TapePiece(washi: name, length: piece.length, place: piece.place),
      );
    }
    final count = _pieces.length;
    final spot = spotFor(count);
    add(
      TapePiece(
        washi: name,
        length: 150,
        place: Placement(
          Offset(spot.dx.clamp(84, leafSize.width - 84), spot.dy),
          angle: count.isEven ? -.08 : .06,
        ),
      ),
    );
  }

  void setBrush({int? color, double? width, bool? erase}) {
    inkColor = color ?? inkColor;
    inkWidth = width ?? inkWidth;
    erasing = erase ?? (color == null && width == null && erasing);
    notifyListeners();
  }

  /// How the next words will look.
  TextPiece lettering;

  /// Words that are on the page but not yet a step to undo.
  bool get _isWriting => !isHolding && !identical(_pieces, _history.value);

  /// Shows words while they are being written. All of it is one step, however
  /// many letters it took, and that step ends with the next thing that is done.
  void write(TextPiece piece) {
    final isOnPage = selected is TextPiece;
    if (piece.text.isEmpty) {
      if (!isOnPage) return;
      _pieces = [..._pieces]..removeAt(_selected!);
      _selected = null;
      if (listEquals(_pieces, _history.value)) _pieces = _history.value;
    } else if (isOnPage) {
      _replaceSelected(piece);
    } else {
      _pieces = [..._pieces, piece];
      _selected = _pieces.length - 1;
    }
    notifyListeners();
  }

  /// Ends the writing and leaves the words where they are.
  void letGo() {
    _commit();
    _selected = null;
    notifyListeners();
  }

  int? _hit(Offset point) {
    for (var i = _pieces.length - 1; i >= 0; i--) {
      final piece = _pieces[i];
      if (piece is PlacedPiece && pieceContains(piece, point)) return i;
    }
    return null;
  }

  void tap(Offset point) {
    _commit();
    if (_tool == DecorateTool.draw) {
      if (erasing) {
        _erase(point);
      } else {
        _pieces = [
          ..._pieces,
          StrokePiece(color: inkColor, width: inkWidth, points: [point]),
        ];
      }
      _commit();
    } else {
      _selected = _hit(point);
    }
    notifyListeners();
  }

  void touchStart(Offset point, {required int fingers}) {
    if (!isHolding) _commit();
    _from = point;
    if (_tool == DecorateTool.draw) {
      // A second finger must not add a line of its own.
      if (_touch != _Touch.none) return;
      _touch = erasing ? _Touch.erase : _Touch.stroke;
      if (erasing) {
        _erase(point);
      } else {
        _pieces = [
          ..._pieces,
          StrokePiece(color: inkColor, width: inkWidth, points: [point]),
        ];
      }
      return notifyListeners();
    }
    if (_touch == _Touch.ignored) return;
    if (_touch == _Touch.tape) {
      // A second finger was not meant to lay tape.
      _pieces = _history.value;
      _selected = null;
      _touch = _Touch.ignored;
      return notifyListeners();
    }
    if (_touch == _Touch.move || _touch == _Touch.grip) {
      // A finger joined or left, so the same piece goes on from here.
      _touch = _Touch.move;
      _origin = selected;
      return;
    }
    final held = selected;
    // Tape goes over everything. Only a piece that was picked first can move.
    final laying = _tool == DecorateTool.washi;
    if (held != null && fingers > 1) {
      _touch = _Touch.move;
    } else if (held != null && (gripOf(held) - point).distance < gripReach) {
      _touch = _Touch.grip;
    } else if (laying && held != null && pieceContains(held, point)) {
      _touch = _Touch.move;
    } else if (!laying && _hit(point) != null) {
      _selected = _hit(point);
      _touch = _Touch.move;
    } else if (laying && fingers == 1) {
      _touch = _Touch.tape;
      _pieces = [..._pieces, tapeBetween(washi, point, point)];
      _selected = _pieces.length - 1;
    } else {
      _selected = null;
      _touch = _Touch.none;
    }
    _origin = selected;
    notifyListeners();
  }

  void touchMove(Offset point, {double scale = 1, double turn = 0}) {
    switch (_touch) {
      case _Touch.none || _Touch.ignored:
        return;
      case _Touch.move:
        final origin = _origin!;
        final moved = resized(origin, scale, turn);
        _replaceSelected(
          moved.at(
            Placement(
              keepOnLeaf(origin.place.center + point - _from),
              scale: moved.place.scale,
              angle: moved.place.angle,
            ),
          ),
        );
      case _Touch.grip:
        _replaceSelected(pullGrip(_origin!, point));
      case _Touch.tape:
        _replaceSelected(tapeBetween(washi, _from, point));
      case _Touch.stroke:
        final stroke = _pieces.last as StrokePiece;
        if ((stroke.points.last - point).distance < 2.5) return;
        _pieces = [
          ..._pieces.take(_pieces.length - 1),
          StrokePiece(
            color: stroke.color,
            width: stroke.width,
            points: [...stroke.points, point],
          ),
        ];
      case _Touch.erase:
        _erase(point);
    }
    notifyListeners();
  }

  void touchEnd({required int fingersLeft}) {
    if (fingersLeft > 0) return;
    if (_touch == _Touch.tape) {
      // Too short to be meant.
      if ((selected! as TapePiece).length < 26) _pieces = _history.value;
      // Left alone, so the next tape can start right beside it.
      _selected = null;
    }
    _touch = _Touch.none;
    _commit();
    notifyListeners();
  }

  void add(PlacedPiece piece) {
    _pieces = [..._pieces, piece];
    _selected = _pieces.length - 1;
    _commit();
    notifyListeners();
  }

  void replaceSelected(PlacedPiece piece) {
    _replaceSelected(piece);
    _commit();
    notifyListeners();
  }

  void removeSelected() {
    if (_selected == null) return;
    _pieces = [..._pieces]..removeAt(_selected!);
    _selected = null;
    _commit();
    notifyListeners();
  }

  void undo() => _step(_history.undo);
  void redo() => _step(_history.redo);

  void _step(VoidCallback step) {
    if (isHolding) return;
    _commit();
    step();
    _pieces = _history.value;
    _selected = null;
    notifyListeners();
  }

  void _replaceSelected(PlacedPiece piece) =>
      _pieces = [..._pieces]..[_selected!] = piece;

  void _erase(Offset point) {
    if (!_pieces.any((p) => p is StrokePiece && strokeTouches(p, point))) {
      return;
    }
    _pieces = [
      for (final piece in _pieces)
        if (piece is! StrokePiece || !strokeTouches(piece, point)) piece,
    ];
  }

  void _commit() {
    if (!identical(_pieces, _history.value)) _history.push(_pieces);
  }
}

/// A free spot for the next sticker, so new ones do not cover each other.
Offset spotFor(int count) {
  const spots = [
    Offset(74, 112),
    Offset(268, 200),
    Offset(270, 106),
    Offset(74, 212),
    Offset(170, 262),
  ];
  return keepOnLeaf(
    spots[count % spots.length] + Offset(0, (count ~/ spots.length) * 12.0),
  );
}
