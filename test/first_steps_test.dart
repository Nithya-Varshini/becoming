import 'package:becoming/core/services/media_service.dart';
import 'package:becoming/data/models/profile.dart';
import 'package:becoming/features/home/view/home_screen.dart';
import 'package:becoming/features/onboarding/view/goals_screen.dart';
import 'package:becoming/features/onboarding/view/reminders_screen.dart';
import 'package:becoming/router/app_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MediaService media;
  setUpAll(() async => media = await loadApp());

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.tap(find.text(text).last);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  testWidgets('the first steps lead to Today with one task', (tester) async {
    final storage = await startApp(tester, media, profile: const Profile());
    await tap(tester, 'Get started');
    await tap(tester, 'Next');
    await tap(tester, 'Got it');
    await tester.enterText(find.byType(TextField), 'Asha');
    await tester.pump();
    await tap(tester, 'Next');
    expect(find.text('Create your first task'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Drink 2 litres');
    await tester.pump();
    await tap(tester, 'Next');
    expect(find.text('Earn six belts'), findsOneWidget);
    await tap(tester, 'Next');
    await tap(tester, 'Custom');
    await tester.ensureVisible(find.text('50 days'));
    await tap(tester, 'Next');
    await tap(tester, 'Next');
    expect(find.byType(RemindersScreen), findsOneWidget);

    // Going back and on again changes the task, and doesn't add another.
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(GoalsScreen), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'someone fit');
    await tap(tester, 'Next');
    await tap(tester, 'Not now');

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Day 1/50'), findsOneWidget);
    expect(storage.readTasks(), hasLength(1));
    expect(storage.readTasks().single['becoming'], 'someone fit');
  });

  testWidgets('another task skips the belts and reminders', (tester) async {
    final storage = await startApp(tester, media, tasks: [sample(0, 3)]);
    GoRouter.of(tester.element(find.byType(HomeScreen)))
        .push(AppRoutes.newTask);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Create a new task'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Read');
    await tester.pump();
    await tap(tester, 'Next');
    expect(find.text('For how many days?'), findsOneWidget);
    await tap(tester, 'Next');
    await tap(tester, 'Skip');
    expect(find.text('Added. Today is day 1'), findsOneWidget);
    expect(storage.readTasks(), hasLength(2));
    await tester.pump(const Duration(seconds: 5));
  });
}
