import 'dart:convert';

import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// Everything the app remembers, kept on the phone with Hive.
/// Each value is stored as JSON text, so no generated code is needed.
class StorageService {
  StorageService._(this._settings, this._tasks, this._entries);

  static Future<StorageService> open() async {
    await Hive.initFlutter();
    return StorageService._(
      await Hive.openBox<String>('settings'),
      await Hive.openBox<String>('tasks'),
      await Hive.openBox<String>('entries'),
    );
  }

  static const _profileKey = 'profile';

  final Box<String> _settings;
  final Box<String> _tasks;
  final Box<String> _entries;

  Map<String, dynamic>? readProfile() {
    final text = _settings.get(_profileKey);
    return text == null ? null : _decode(text);
  }

  Future<void> writeProfile(Map<String, dynamic> json) =>
      _settings.put(_profileKey, jsonEncode(json));

  List<Map<String, dynamic>> readTasks() => _tasks.values.map(_decode).toList();

  Future<void> writeTask(String id, Map<String, dynamic> json) =>
      _tasks.put(id, jsonEncode(json));

  Future<void> deleteTask(String id) => _tasks.delete(id);

  List<Map<String, dynamic>> readEntries() =>
      _entries.values.map(_decode).toList();

  Future<void> writeEntry(String key, Map<String, dynamic> json) =>
      _entries.put(key, jsonEncode(json));

  Future<void> deleteEntry(String key) => _entries.delete(key);

  static Map<String, dynamic> _decode(String text) =>
      jsonDecode(text) as Map<String, dynamic>;
}
