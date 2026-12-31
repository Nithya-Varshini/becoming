import 'package:becoming/core/services/media_service.dart';
import 'package:becoming/core/utils/day.dart';
import 'package:becoming/data/models/entry.dart';
import 'package:becoming/data/models/task.dart';
import 'package:becoming/features/home/view/home_screen.dart';
import 'package:becoming/features/onboarding/view/widget_screen.dart';
import 'package:becoming/features/tasks/bloc/tasks_bloc.dart';
import 'package:becoming/features/tasks/services/widget_plan.dart';
import 'package:becoming/core/services/streak_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MediaService media;
  setUpAll(() async => media = await loadApp());

  TasksState stateOf(List<(Task, List<Entry>)> tasks) => TasksBloc.onDay(
    TasksState(
      tasks: [for (final t in tasks) t.$1],
      entries: [for (final t in tasks) ...t.$2],
      today: today,
      streak: const Streak(),
    ),
    today,
  );
  List<Map<String, dynamic>> daysOf(TasksState state) =>
      (widgetPlan(state)['days'] as List).cast();
  Entry doneToday(int id) => Entry(taskId: '$id', day: today);

  test('the coming days, if the app stays closed', () {
    final days = daysOf(stateOf([sample(0, 21, name: 'Drink')]));
    expect(days.first['day'], dayKey(today));
    expect(days.first['count'], '21');
    expect(days.first['moods'], ['morning', 'power', 'cheer', 'late']);
    // One missed day, and then two.
    expect(days[1]['count'], '20');
    expect(days[1]['moods'], everyElement('save'));
    expect(days[2]['count'], '0');
    expect(days[2]['moods'], everyElement('startSmall'));
  });

  test('half done, all done and 60 days', () {
    final (a, aDays) = sample(0, 21);
    final b = sample(1, 5);
    var day = daysOf(
      stateOf([
        (a, [...aDays, doneToday(0)]),
        b,
      ]),
    ).first;
    expect(day['moods'], everyElement('oneLeft'));
    expect(day['count'], '22');
    day = daysOf(
      stateOf([
        (a, [...aDays, doneToday(0)]),
      ]),
    ).first;
    expect(day['moods'], ['allDone', 'allDone', 'rest', 'rest']);
    final (c, cDays) = sample(0, 59);
    day = daysOf(
      stateOf([
        (c, [...cDays, doneToday(0)]),
        b,
      ]),
    ).first;
    expect(day['moods'], everyElement('onFire'));
  });

  test('knows when a paused task comes back', () {
    final (task, done) = sample(0, 21);
    final back = addDays(today, 20);
    final days = daysOf(
      stateOf([(task.pausedUntil(back, today: today), done)]),
    );
    expect(days.first['words'], everyElement('On a break'));
    final then = days.firstWhere((d) => d['day'] == dayKey(back));
    expect(then['moods'], contains('morning'));
    expect(then['count'], '21');
  });

  test('the first day, and how much is left', () {
    expect(widgetMoods(stateOf([sample(0, 0)])).first, (
      WidgetMood.firstDay,
      'Day 1 is today!',
    ));
    final (first, before) = sample(0, 21);
    (WidgetMood, String) withTasks(int count, int done) => widgetMoods(
      stateOf([
        (first, [...before, doneToday(0)]),
        for (var i = 1; i < count; i++)
          (sample(i, 0).$1, [if (i < done) doneToday(i)]),
      ]),
    ).first;
    expect(withTasks(5, 1), (WidgetMood.nice, 'Nice! 4 to go'));
    expect(withTasks(5, 2), (WidgetMood.nice, 'Nice! 3 to go'));
    expect(withTasks(5, 3), (WidgetMood.halfway, 'Halfway there!'));
    expect(withTasks(5, 4), (WidgetMood.oneLeft, 'Just 1 to go!'));
  });

  test('the big days', () {
    String wordOn(int day) {
      final (task, days) = sample(0, day - 1, path: 1000);
      return widgetMoods(
        stateOf([
          (task, [...days, doneToday(0)]),
        ]),
      ).first.$2;
    }

    expect(wordOn(7), 'One full week!');
    expect(wordOn(100), '100 days. Wow!');
    expect(wordOn(200), '200 days. Wow!');
    expect(wordOn(365), '1 year. Amazing!');
    expect(wordOn(548), '1.5 years strong!');
    expect(wordOn(730), '2 years. Wow!');
    expect(wordOn(1000), 'You are a legend!');
    expect(wordOn(1100), '1,100 days. Wow!');
    // An unbroken streak is not a new best every day.
    expect(wordOn(30), 'All done today!');
    expect(wordOn(101), 'All done today!');
  });

  test('back after a missed day, and past the old best', () {
    WidgetMood after(int days, Set<int> missed) {
      final (task, done) = sample(0, days, missed: missed);
      return widgetMoods(
        stateOf([
          (task, [...done, doneToday(0)]),
        ]),
      ).first.$1;
    }

    // Twenty days, one missed: 19. Then 20, and 21 today.
    expect(after(21, {20}), WidgetMood.back);
    expect(after(22, {20}), WidgetMood.best);
    expect(after(23, {20}), WidgetMood.allDone);
  });

  group('the page that asks', () {
    void phone({required bool canPin, List<String>? calls}) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('becoming/widget'), (
            call,
          ) async {
            calls?.add(call.method);
            return call.method == 'save' ? null : canPin;
          });
    }

    tearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('becoming/widget'),
            null,
          ),
    );

    Future<void> tap(WidgetTester tester, String text) async {
      await tester.tap(find.text(text));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    final starting = asha.copyWith(onboarded: false);

    testWidgets('comes after the reminders', (tester) async {
      final calls = <String>[];
      phone(canPin: true, calls: calls);
      await startApp(tester, media, profile: starting, tasks: [sample(0, 0)]);
      await tap(tester, 'Not now');
      expect(find.byType(WidgetScreen), findsOneWidget);
      await tap(tester, 'Add widget');
      expect(calls, contains('pin'));
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('is left out when the phone can’t add it', (tester) async {
      phone(canPin: false);
      await startApp(tester, media, profile: starting, tasks: [sample(0, 0)]);
      await tap(tester, 'Not now');
      expect(find.byType(WidgetScreen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });
}
