import 'dart:io';

import 'package:flutter/services.dart';

import 'package:dayleaf/features/reminders/data/reminder_desk.dart';

/// Talks to ios/Runner/Reminders.swift.
class DeviceReminderDesk implements ReminderDesk {
  static const _channel = MethodChannel('dayleaf/reminders');

  @override
  bool get isSupported => Platform.isIOS;

  @override
  Future<bool> allow() async =>
      isSupported && (await _channel.invokeMethod<bool>('allow') ?? false);

  @override
  Future<void> plan(List<Reminder> reminders, ReminderButtons buttons) async {
    if (!isSupported) return;
    await _channel.invokeMethod<void>('plan', {
      'done': buttons.done,
      'later': buttons.later,
      'items': [
        for (final reminder in reminders)
          {
            'key': _write(reminder.key),
            'title': reminder.title,
            'body': reminder.body,
            'picture': ?reminder.picture,
            // Parts of the clock, so it stays right when the time zone changes.
            'at': [
              reminder.at.year,
              reminder.at.month,
              reminder.at.day,
              reminder.at.hour,
              reminder.at.minute,
            ],
          },
      ],
    });
  }

  @override
  Future<void> forget(List<TaskKey> tasks) async {
    if (!isSupported || tasks.isEmpty) return;
    await _channel.invokeMethod<void>('forget', [...tasks.map(_write)]);
  }

  @override
  Future<List<TaskKey>> takeDone() async {
    if (!isSupported) return const [];
    final keys = await _channel.invokeListMethod<String>('takeDone');
    return [...?keys?.map(_read).nonNulls];
  }

  @override
  Future<TaskKey?> takeOpened() async {
    if (!isSupported) return null;
    final key = await _channel.invokeMethod<String>('takeOpened');
    return key == null ? null : _read(key);
  }

  @override
  void listen(void Function() onNews) {
    if (!isSupported) return;
    _channel.setMethodCallHandler((call) async => onNews());
  }

  static String _write(TaskKey key) => '${key.$1}|${key.$2}';

  static TaskKey? _read(String key) {
    final at = key.lastIndexOf('|');
    return at < 1 ? null : (key.substring(0, at), key.substring(at + 1));
  }
}
