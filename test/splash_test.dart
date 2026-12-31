import 'package:becoming/core/services/media_service.dart';
import 'package:becoming/features/home/view/home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MediaService media;
  setUpAll(() async => media = await loadApp());

  /// Pictures only load outside the test's own clock.
  Future<void> load(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump();
    }
  }

  for (final (name, size, moving) in [
    ('a small phone', const Size(320, 568), true),
    ('a large phone', const Size(430, 932), true),
    ('animations off', const Size(360, 780), false),
  ]) {
    testWidgets('the splash screen makes way for Today: $name', (tester) async {
      await startApp(
        tester,
        media,
        tasks: [sample(0, 5)],
        size: size,
        moving: moving,
        splash: true,
      );
      await load(tester);
      expect(find.byKey(const ValueKey('splash')), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      for (var i = 0; i < 24; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byKey(const ValueKey('splash')), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  }
}
