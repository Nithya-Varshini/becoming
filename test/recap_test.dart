import 'package:becoming/core/utils/day.dart';
import 'package:becoming/data/models/entry.dart';
import 'package:becoming/data/models/task.dart';
import 'package:becoming/features/recaps/bloc/recap_bloc.dart';
import 'package:becoming/features/recaps/services/recap_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = RecapService();
  final start = DateTime(2026, 1, 5);
  final task = Task(
    id: 'a',
    name: 'Draw',
    icon: 'study',
    pathDays: 100,
    startDay: start,
  );

  /// [done] days in a row, with a clip on the day numbers in [filmed].
  List<Entry> days(int done, Set<int> filmed) => [
    for (var i = 1; i <= done; i++)
      Entry(
        taskId: 'a',
        day: addDays(start, i - 1),
        clip: filmed.contains(i) ? '$i.mp4' : null,
      ),
  ];

  test('a recap opens after seven days with two clips', () {
    expect(service.recentOf(task, days(6, {1, 2})), isNull);
    expect(service.recentOf(task, days(7, {1})), isNull);
    final recap = service.recentOf(task, days(7, {1, 5}))!;
    expect(recap.title, 'Days 1 to 7');
    expect(recap.clips.map((c) => c.dayNumber), [1, 5]);
  });

  test('the recent one has only the last seven days', () {
    final recap = service.recentOf(task, days(11, {1, 4, 5, 11}))!;
    expect(recap.title, 'Days 5 to 11');
    expect(recap.clips.map((c) => c.dayNumber), [5, 11]);
  });

  test('past recaps, the last finished first', () {
    final entries = days(31, {1, 2, 20});
    expect(service.past([task], entries).map((r) => r.title), [
      'Your first 30 days',
      'Your first 7 days',
    ]);
    // Nothing was filmed lately, so the task page opens a past one.
    expect(service.newest(task, entries)!.part, '30');
    expect(service.find(task, '7', entries)!.clips, hasLength(2));
    expect(service.find(task, '100', entries), isNull);
  });

  test('says what is missing', () {
    expect(service.closed(task, days(3, {1, 2}))!.why, 'Opens after day 7');
    expect(service.closed(task, days(9, {9}))!.why, 'Film 1 more day to open');
    expect(service.closed(task, days(9, {1}))!.why, 'Film 2 days to open');
    expect(service.closed(task, days(9, {8, 9})), isNull);
  });

  test('going through the clips', () async {
    final bloc = RecapBloc(clips: 3);
    Future<void> add(RecapEvent event) async {
      bloc.add(event);
      await pumpEventQueue();
    }

    await add(const RecapSkipped(forward: false));
    expect(bloc.state.index, 0);
    await add(const RecapClipEnded(0));
    expect(bloc.state.index, 1);
    // A late message from the clip before.
    await add(const RecapClipEnded(0));
    expect(bloc.state.index, 1);
    await add(const RecapHeld(held: true));
    expect(bloc.state.held, isTrue);
    await add(const RecapSkipped(forward: true));
    expect((bloc.state.index, bloc.state.held), (2, false));
    await add(const RecapClipEnded(2));
    expect(bloc.state.ended, isTrue);
    await add(const RecapRestarted());
    expect((bloc.state.index, bloc.state.ended), (0, false));
    await bloc.close();
  });
}
