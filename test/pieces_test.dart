import 'dart:convert';
import 'dart:io';

import 'package:becoming/core/avatar/avatar_spec.dart';
import 'package:becoming/core/theme/app_theme.dart';
import 'package:becoming/core/widgets/screen.dart';
import 'package:becoming/core/widgets/task_row.dart';
import 'package:becoming/core/widgets/user_picture.dart';
import 'package:becoming/data/models/profile.dart';
import 'package:becoming/features/debug/view/pieces_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await AvatarSpec.load();
    // The test's own font is much wider than the app's.
    final fonts =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final font in fonts.cast<Map<String, dynamic>>()) {
      final loader = FontLoader(font['family'] as String);
      for (final file in (font['fonts'] as List).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(file['asset'] as String));
      }
      await loader.load();
    }
  });

  Future<void> show(
    WidgetTester tester,
    Widget page, {
    double textSize = 1,
  }) async {
    tester.view.physicalSize = const Size(360, 4600);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textSize;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      MaterialApp(theme: appTheme(dark: false), home: page),
    );
    await tester.pump();
  }

  for (final dark in [false, true]) {
    for (final textSize in [1.0, 1.3]) {
      testWidgets(
        'the shared pieces fit a narrow phone, dark: $dark, text: $textSize',
        (tester) async {
          // Anything that doesn't fit makes the test fail by itself.
          await show(tester, PiecesScreen(dark: dark), textSize: textSize);
          expect(find.byType(TaskRow), findsNWidgets(4));
        },
      );
    }
  }

  testWidgets('a tap anywhere on a task row ticks it', (tester) async {
    await show(tester, const PiecesScreen());
    TickMark tick() => tester.widget(find.byType(TickMark).first);
    expect(tick().done, isFalse);
    await tester.tap(find.text('Drink 2 litres').last);
    await tester.pump();
    expect(tick().done, isTrue);
  });

  testWidgets('asking first gives the answer, and closing means no', (
    tester,
  ) async {
    bool? answer;
    await show(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => answer = await confirm(
            context,
            title: 'Delete?',
            message: 'It is gone then.',
            action: 'Delete it',
          ),
          child: const Text('Ask'),
        ),
      ),
    );
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete it'));
    await tester.pumpAndSettle();
    expect(answer, isTrue);

    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(answer, isFalse);
  });

  test('every picture of the user is there', () {
    for (final face in Face.values) {
      expect(File(face.asset).existsSync(), isTrue, reason: face.asset);
    }
  });

  test('new users start in light mode, others keep their choice', () {
    expect(const Profile().darkMode, isFalse);
    for (final dark in [true, false]) {
      final saved = const Profile().copyWith(darkMode: dark).toJson();
      expect(Profile.fromJson(saved).darkMode, dark);
    }
  });
}
