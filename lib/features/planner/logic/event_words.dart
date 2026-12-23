import 'package:dayleaf/features/planner/data/day_event.dart';
import 'package:dayleaf/l10n/words.dart';

extension EventWords on DayEvent {
  /// The name as it is shown: a suggestion follows the language of the app, and
  /// what the user wrote stays as it is.
  String nameIn(Words words) => switch (ready) {
    final task? => words.readyTask(task.name),
    null => title,
  };
}
