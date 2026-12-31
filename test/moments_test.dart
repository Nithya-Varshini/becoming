import 'package:becoming/core/services/media_service.dart';
import 'package:becoming/features/home/view/all_done_screen.dart';
import 'package:becoming/features/home/view/home_screen.dart';
import 'package:becoming/features/streak/view/sixty_screen.dart';
import 'package:becoming/features/tasks/bloc/tasks_bloc.dart';
import 'package:becoming/features/tasks/view/new_belt_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MediaService media;
  setUpAll(() async => media = await loadApp());

  /// Long enough for the belt to change and a page to come in.
  Future<void> wait(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  for (final (done, belt) in [(6, 'Yellow'), (29, 'Orange'), (99, 'Teal')]) {
    testWidgets('$belt belt, with everything moving', (tester) async {
      await startApp(
        tester,
        media,
        tasks: [sample(0, done, path: 1000), sample(1, 1)],
        moving: true,
      );
      tester
          .element(find.byType(HomeScreen))
          .read<TasksBloc>()
          .add(const TaskCompleted('0', celebrate: false));
      await wait(tester);
      expect(find.byType(NewBeltScreen), findsOneWidget);
      expect(find.text('$belt belt'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('60 days first, then the night screen', (tester) async {
    await startApp(tester, media, tasks: [sample(0, 59)]);
    tester
        .element(find.byType(HomeScreen))
        .read<TasksBloc>()
        .add(const TaskCompleted('0', celebrate: false));
    await wait(tester);
    expect(find.byType(SixtyScreen), findsOneWidget);
    await tester.tap(find.text('Keep going'));
    await wait(tester);
    expect(find.byType(AllDoneScreen), findsOneWidget);
    expect(find.text('1 of 1 done today, none filmed'), findsOneWidget);
    await tester.tap(find.text('Good night'));
    await wait(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
