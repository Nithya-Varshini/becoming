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
    expect(days.first['count'], 21);
    expect(days.first['moods'], ['ready', 'whenToday', 'hurry']);
    expect(days.first['title'], '1 task left');
    expect(days.first['line'], 'Next: Drink');
    expect(days.first['done'], [true, true, true, true, true, true, false]);
    // One missed day, and then two.
    expect(days[1]['count'], 20);
    expect(days[1]['moods'], everyElement('allGood'));
    expect(days[2]['count'], 0);
    expect(days[2]['moods'], everyElement('startAgain'));
    expect(days.last['done'], everyElement(isFalse));
  });

  test('one done, all done and 60 days', () {
    final (a, aDays) = sample(0, 21);
    final b = sample(1, 5);
    var day = daysOf(
      stateOf([
        (a, [...aDays, doneToday(0)]),
        b,
      ]),
    ).first;
    expect(day['moods'], everyElement('nice'));
    expect(day['count'], 22);
    day = daysOf(
      stateOf([
        (a, [...aDays, doneToday(0)]),
      ]),
    ).first;
    expect(day['moods'], everyElement('rest'));
    expect(day['title'], 'All done for today');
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
    expect(days.first['title'], 'No tasks today');
    final then = days.firstWhere((d) => d['day'] == dayKey(back));
    expect(then['title'], '1 task left');
    expect(then['count'], 21);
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
