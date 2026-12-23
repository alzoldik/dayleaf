import 'package:dayleaf/features/planner/data/journal.dart';

abstract interface class JournalStore {
  /// Null when nothing was saved yet.
  Future<Journal?> load();

  Future<void> save(Journal journal);
}
