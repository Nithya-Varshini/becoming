import 'package:becoming/core/services/media_service.dart';
import 'package:becoming/core/services/streak_service.dart';
import 'package:becoming/core/utils/day.dart';
import 'package:becoming/data/models/entry.dart';
import 'package:becoming/data/models/task.dart';
import 'package:becoming/features/home/view/home_screen.dart';
import 'package:becoming/features/tasks/bloc/tasks_bloc.dart';
import 'package:becoming/features/tasks/services/tasks_service.dart';
import 'package:becoming/router/app_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MediaService media;
  setUpAll(() async => media = await loadApp());

  final monday = DateTime(2026, 12, 7);
  Task task(String id) => Task(
    id: id,
    name: 'Task $id',
    icon: 'drink',
    pathDays: 100,
    startDay: monday,
  );

  /// Tasks done on the first three days, and opened on [day].
  Future<TasksState> openOn(DateTime day, List<Task> tasks) async {
    final storage = MemoryStorage();
    for (final t in tasks) {
      await storage.writeTask(t.id, t.toJson());
    }
    for (var i = 0; i < 3; i++) {
      final e = Entry(taskId: tasks.first.id, day: addDays(monday, i));
      await storage.writeEntry(e.key, e.toJson());
    }
    final bloc = TasksBloc(
      TasksService(storage, media),
      const StreakService(),
      clock: () => day,
    );
    addTearDown(bloc.close);
    return bloc.state;
  }

  final thursday = addDays(monday, 3);
  final back = addDays(monday, 10);

  test('the task comes back by itself, and the streak waits', () async {
    final paused = task('a').pausedUntil(back, today: thursday);
    var state = await openOn(addDays(back, -1), [paused]);
    expect(state.active, isEmpty);
    expect(state.streak.count, 3);
    expect(dayOrBack(state, paused), 'Back on 17 Dec');

    state = await openOn(back, [paused]);
    expect(state.active, hasLength(1));
    expect(state.streak.count, 3);
    expect(state.streak.missedInARow, 0);
    expect(dayOrBack(state, paused), 'Day 4/100');
  });

  test('the streak only waits while every task is paused', () async {
    final paused = task('a').pausedUntil(back, today: thursday);
    final state = await openOn(back, [paused, task('b')]);
    expect(state.streak.count, 0);
  });

  test('starting again early ends the pause', () {
    final paused = task('a').pausedUntil(back, today: thursday);
    final friday = addDays(thursday, 1);
    final again = paused.startedAgain(friday);
    expect(again.isPausedOn(thursday), isTrue);
    expect(again.isPausedOn(friday), isFalse);
    expect(paused.startedAgain(thursday).pauses, isEmpty);
    expect(Task.fromJson(again.toJson()), again);
  });

  test('a task paused by an older version stays paused', () async {
    final old = Task.fromJson(
      task('a').toJson()
        ..remove('pauses')
        ..['paused'] = true,
    );
    final state = await openOn(back, [old]);
    expect(state.active, isEmpty);
    expect(dayOrBack(state, old), 'Paused');
    // The day of that pause isn't known, so nothing is given back.
    expect(state.streak.count, 0);
    expect(old.startedAgain(back).pauses, isEmpty);
  });

  testWidgets('pausing a task from its page', (tester) async {
    await startApp(tester, media, tasks: [sample(0, 11), sample(1, 3)]);
    final home = tester.element(find.byType(HomeScreen));
    final bloc = home.read<TasksBloc>();
    Future<void> wait() async {
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    GoRouter.of(home).go(AppRoutes.me);
    await wait();
    await tester.tap(find.text('Task 0'));
    await wait();
    await tester.tap(find.bySemanticsLabel('Edit task'));
    await wait();
    await tester.ensureVisible(find.text('Pause task'));
    await tester.tap(find.text('Pause task'));
    await wait();
    await tester.tap(find.text('3 days'));
    await tester.pump();
    final until = addDays(today, 3);
    await tester.ensureVisible(find.text('Pause until ${dayAndMonth(until)}'));
    await tester.tap(find.text('Pause until ${dayAndMonth(until)}'));
    await wait();

    expect(find.text('Back on ${dayAndMonth(until)}'), findsOneWidget);
    expect(bloc.state.active, hasLength(1));
  });
}
