import 'dart:convert';
import 'dart:io';

import 'package:becoming/app.dart';
import 'package:becoming/core/avatar/avatar_spec.dart';
import 'package:becoming/core/belts.dart';
import 'package:becoming/core/network/api_client.dart';
import 'package:becoming/core/services/media_service.dart';
import 'package:becoming/core/services/reminder_service.dart';
import 'package:becoming/core/services/storage_service.dart';
import 'package:becoming/core/services/usage_service.dart';
import 'package:becoming/core/utils/day.dart';
import 'package:becoming/core/widgets/app_dock.dart';
import 'package:becoming/core/widgets/task_row.dart';
import 'package:becoming/data/models/entry.dart';
import 'package:becoming/data/models/profile.dart';
import 'package:becoming/data/models/task.dart';
import 'package:becoming/features/home/view/all_done_screen.dart';
import 'package:becoming/features/home/view/home_screen.dart';
import 'package:becoming/features/streak/view/progress_screen.dart';
import 'package:becoming/features/tasks/bloc/tasks_bloc.dart';
import 'package:becoming/features/tasks/view/new_belt_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Forgets everything after each test, and never waits for the disk.
class _Memory implements StorageService {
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MediaService media;
  final today = dayOf(DateTime.now());

  setUpAll(() async {
    final folder = Directory.systemTemp.createTempSync('becoming_today');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => folder.path,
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
    media = await MediaService.open();
  });

  /// Opens Today with one task for each number of days done before today.
  Future<TasksBloc> open(
    WidgetTester tester,
    List<int> days, {
    double textSize = 1,
    bool moving = false,
  }) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textSize;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: !moving);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final storage = _Memory();
    await storage.writeProfile(
      Profile(
        name: 'Asha',
        onboarded: true,
        lastOpenDay: dayKey(today),
      ).toJson(),
    );
    for (final (i, done) in days.indexed) {
      final start = addDays(today, -done);
      await storage.writeTask(
        '$i',
        Task(
          id: '$i',
          name: 'Task $i',
          icon: taskIcons[i],
          pathDays: 100,
          startDay: start,
        ).toJson(),
      );
      for (var d = 0; d < done; d++) {
        final entry = Entry(taskId: '$i', day: addDays(start, d));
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
        api: ApiClient(),
      ),
    );
    await tester.pump();
    return tester.element(find.byType(HomeScreen)).read<TasksBloc>();
  }

  Future<void> tick(WidgetTester tester, String name) async {
    await tester.tap(find.text(name));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Skip'), findsOneWidget);
  }

  Future<void> choose(WidgetTester tester, String choice) async {
    await tester.tap(find.text(choice));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  testWidgets('a ticked task leaves the list', (tester) async {
    final bloc = await open(tester, [11, 3]);
    expect(find.text('2 tasks left today'), findsOneWidget);
    expect(find.text('Day 12/100'), findsOneWidget);

    await tick(tester, 'Task 0');
    expect(find.text('Day 12/100 done'), findsOneWidget);
    expect(bloc.state.streak.count, 12);
    await choose(tester, 'Skip');
    expect(find.byType(TaskRow), findsOneWidget);
    expect(find.text('1 of 2 done'), findsOneWidget);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Undo'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('tapping outside the sheet is the same as Skip', (tester) async {
    await open(tester, [11, 3]);
    await tick(tester, 'Task 1');
    await tester.tapAt(const Offset(180, 20));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.byType(TaskRow), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('See progress opens Progress', (tester) async {
    await open(tester, [11, 3]);
    await tick(tester, 'Task 0');
    await choose(tester, 'See progress');
    expect(find.byType(ProgressScreen), findsOneWidget);
    expect(find.text('12 days in a row'), findsOneWidget);
    expect(find.text('18 days to orange'), findsOneWidget);
  });

  for (final choice in ['Skip', 'See progress']) {
    testWidgets('a new belt is shown after $choice', (tester) async {
      await open(tester, [6, 3]);
      await tick(tester, 'Task 0');
      expect(find.byType(NewBeltScreen), findsNothing);
      await choose(tester, choice);
      expect(find.byType(NewBeltScreen), findsOneWidget);
    });
  }

  testWidgets('a new belt is not lost when the day is filmed', (tester) async {
    final bloc = await open(tester, [6, 3]);
    await tick(tester, 'Task 0');
    bloc.add(const TaskCompleted('0', note: 'filmed'));
    await tester.pump();
    expect(bloc.state.completion!.newBelt, Belt.yellow);
    expect(bloc.state.completion!.celebrate, isTrue);
    await tester.pump(const Duration(seconds: 1));
    // Only once: filming the same day again is not a new belt.
    bloc.add(const TaskCompleted('0', note: 'again'));
    await tester.pump();
    expect(bloc.state.completion!.newBelt, isNull);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('back from the camera without a clip, the task is still done', (
    tester,
  ) async {
    await open(tester, [11, 3]);
    await tick(tester, 'Task 0');
    await choose(tester, 'Film it');
    expect(find.byType(HomeScreen), findsNothing);
    GoRouter.of(tester.element(find.byType(Scaffold).last)).pop();
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('1 of 2 done'), findsOneWidget);
    expect(find.byType(TaskRow), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('after the last task the night screen comes by itself', (
    tester,
  ) async {
    await open(tester, [11], textSize: 1.3);
    await tick(tester, 'Task 0');
    expect(find.byType(AllDoneScreen), findsNothing);
    await choose(tester, 'Skip');
    expect(find.byType(AllDoneScreen), findsOneWidget);

    // The phone's back button leads to Today, not out of the app.
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(AllDoneScreen), findsNothing);
    expect(find.text('All done. Go rest, Asha'), findsOneWidget);
    expect(find.text('Good night'), findsNothing);
  });

  testWidgets('a new belt on the last task comes before the night', (
    tester,
  ) async {
    await open(tester, [6]);
    await tick(tester, 'Task 0');
    await choose(tester, 'Skip');
    expect(find.byType(NewBeltScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(AllDoneScreen), findsOneWidget);
  });

  testWidgets('See progress after the last task stays on Progress', (
    tester,
  ) async {
    await open(tester, [11]);
    await tick(tester, 'Task 0');
    await choose(tester, 'See progress');
    expect(find.byType(ProgressScreen), findsOneWidget);
    expect(find.byType(AllDoneScreen), findsNothing);
  });

  testWidgets('the bar stays in place while the page above it changes', (
    tester,
  ) async {
    await open(tester, [11, 3], moving: true);
    final bar = find.byType(AppDock);
    final place = tester.getRect(bar);
    final element = tester.element(bar);
    for (final tab in ['Progress', 'Recaps', 'You', 'Today']) {
      await tester.tap(find.bySemanticsLabel(tab).last);
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        expect(tester.getRect(bar), place);
        expect(tester.element(bar), same(element));
      }
    }
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the back button leads to Today first', (tester) async {
    await open(tester, [11, 3]);
    await tester.tap(find.bySemanticsLabel('Progress'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(HomeScreen), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('without tasks there is only one thing to do', (tester) async {
    await open(tester, []);
    expect(find.text('What will you do every day?'), findsOneWidget);
    expect(find.text('Add a task'), findsOneWidget);
    expect(find.byType(TaskRow), findsNothing);
  });
}
