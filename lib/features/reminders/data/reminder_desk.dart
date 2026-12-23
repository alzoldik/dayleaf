/// One notification: a task on one of its days.
class Reminder {
  const Reminder({
    required this.key,
    required this.at,
    required this.title,
    required this.body,
    this.picture,
  });

  final TaskKey key;
  final DateTime at;
  final String title;
  final String body;

  /// Where its picture is on the device.
  final String? picture;
}

/// A task on one day, as the id of the event and a dayKey.
typedef TaskKey = (String event, String day);

/// What the buttons of a notification say.
typedef ReminderButtons = ({String done, String later});

/// Where reminders are planned: the phone itself, so they come without the app
/// being open and without a network.
abstract interface class ReminderDesk {
  /// False on devices where nothing would come.
  bool get isSupported;

  /// Asks the user the first time. After that it tells what they chose.
  Future<bool> allow();

  /// Replaces everything that was planned before.
  Future<void> plan(List<Reminder> reminders, ReminderButtons buttons);

  /// Takes away what is still on the screen or comes later for these tasks.
  Future<void> forget(List<TaskKey> tasks);

  /// Tasks that were ticked off on a notification since the last time.
  Future<List<TaskKey>> takeDone();

  /// The task whose notification opened the app, once.
  Future<TaskKey?> takeOpened();

  /// Calls back when one of the two above has something new.
  void listen(void Function() onNews);
}
