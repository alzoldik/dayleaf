import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:dayleaf/features/planner/data/journal.dart';
import 'package:dayleaf/features/planner/data/journal_store.dart';

/// Saves on this device only.
class DeviceJournalStore implements JournalStore {
  static const _key = 'journal';
  static const _damagedKey = 'journal_damaged';

  @override
  Future<Journal?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_key);
    if (saved == null) return null;
    try {
      return Journal.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    } catch (_) {
      // Damaged data must not keep the app from opening. A copy stays, because
      // the next save replaces the original.
      await preferences.setString(_damagedKey, saved);
      return const Journal(introSeen: true);
    }
  }

  @override
  Future<void> save(Journal journal) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key, jsonEncode(journal.toJson()));
  }
}
