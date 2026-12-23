/// Undo and redo for a value that is replaced, never changed in place.
class History<T> {
  History(this._value);

  T _value;
  final _past = <T>[];
  final _future = <T>[];

  T get value => _value;
  bool get canUndo => _past.isNotEmpty;
  bool get canRedo => _future.isNotEmpty;

  void push(T next) {
    _past.add(_value);
    _future.clear();
    _value = next;
  }

  void undo() {
    if (!canUndo) return;
    _future.add(_value);
    _value = _past.removeLast();
  }

  void redo() {
    if (!canRedo) return;
    _past.add(_value);
    _value = _future.removeLast();
  }
}
