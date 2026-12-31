import 'dart:convert';
import 'dart:io';

import 'package:becoming/app.dart';
import 'package:becoming/core/avatar/avatar_spec.dart';
import 'package:becoming/core/network/api_client.dart';
import 'package:becoming/core/services/media_service.dart';
import 'package:becoming/core/services/reminder_service.dart';
import 'package:becoming/core/services/storage_service.dart';
import 'package:becoming/core/services/usage_service.dart';
import 'package:becoming/core/services/widget_service.dart';
import 'package:becoming/core/utils/day.dart';
import 'package:becoming/data/models/entry.dart';
import 'package:becoming/data/models/profile.dart';
import 'package:becoming/data/models/task.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Forgets everything after each test, and never waits for the disk.
class MemoryStorage implements StorageService {
  Map<String, dynamic>? _profile;
  final _tasks = <String, Map<String, dynamic>>{};
  final _entries = <String, Map<String, dynamic>>{};

  @override
  Map<String, dynamic>? readProfile() => _profile;

  @override
  Future<void> writeProfile(Map<String, dynamic> json) async => _profile = json;

  @override
  List<Map<String, dynamic>> readTasks() => [..._tasks.values];

  @override
  Future<void> writeTask(String id, Map<String, dynamic> json) async =>
      _tasks[id] = json;

  @override
  Future<void> deleteTask(String id) async => _tasks.remove(id);

  @override
  List<Map<String, dynamic>> readEntries() => [..._entries.values];

  @override
  Future<void> writeEntry(String key, Map<String, dynamic> json) async =>
      _entries[key] = json;

  @override
  Future<void> deleteEntry(String key) async => _entries.remove(key);
}

final today = dayOf(DateTime.now());

/// Someone who has used the app before, and opened it today.
final asha = Profile(name: 'Asha', onboarded: true, lastOpenDay: dayKey(today));

/// Loads the fonts and avatars, and makes a folder for clips.
Future<MediaService> loadApp() async {
  final folder = Directory.systemTemp.createTempSync('becoming_test');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'),
        (_) async => folder.path,
      );
  // The user said no to the camera.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('flutter.baseflow.com/permissions/methods'),
        (call) async => call.method == 'requestPermissions'
            ? {for (final p in call.arguments as List) p as int: 0}
            : 0,
      );
  // A home screen that doesn't let the app add its widget.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('becoming/widget'),
        (_) async => null,
      );
  final fonts =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final font in fonts.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(font['family'] as String);
    for (final file in (font['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(file['asset'] as String));
    }
    await loader.load();
  }
  await AvatarSpec.load();
  return MediaService.open();
}

/// A task and its entries, done on each of the [done] days before today.
(Task, List<Entry>) sample(
  int id,
  int done, {
  String? name,
  String? icon,
  int path = 100,
  Set<int> missed = const {},
}) {
  final start = addDays(today, -done);
  return (
    Task(
      id: '$id',
      name: name ?? 'Task $id',
      icon: icon ?? taskIcons[id],
      pathDays: path,
      startDay: start,
    ),
    [
      for (var d = 0; d < done; d++)
        if (!missed.contains(d)) Entry(taskId: '$id', day: addDays(start, d)),
    ],
  );
}

/// Starts the whole app on a small phone.
Future<MemoryStorage> startApp(
  WidgetTester tester,
  MediaService media, {
  Profile? profile,
  List<(Task, List<Entry>)> tasks = const [],
  Size size = const Size(360, 780),
  double textSize = 1,
  bool moving = false,
  bool splash = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textSize;
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      FakeAccessibilityFeatures(disableAnimations: !moving);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final storage = MemoryStorage();
  await storage.writeProfile((profile ?? asha).toJson());
  for (final (task, entries) in tasks) {
    await storage.writeTask(task.id, task.toJson());
    for (final entry in entries) {
      await storage.writeEntry(entry.key, entry.toJson());
    }
  }
  await tester.pumpWidget(
    BecomingApp(
      key: UniqueKey(),
      storage: storage,
      media: media,
      reminders: ReminderService(),
      usage: UsageService.off(),
      widget: WidgetService(),
      api: ApiClient(),
      splash: splash,
    ),
  );
  await tester.pump();
  return storage;
}
