// Draws the pictures for the Google Play page from the real screens, with
// sample data: flutter test tool/store_graphics.dart
//
// They land in store/graphics/. Run it again after a redesign.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:becoming/app.dart';
import 'package:becoming/core/avatar/avatar_spec.dart';
import 'package:becoming/core/belts.dart';
import 'package:becoming/core/network/api_client.dart';
import 'package:becoming/core/services/media_service.dart';
import 'package:becoming/core/services/reminder_service.dart';
import 'package:becoming/core/services/storage_service.dart';
import 'package:becoming/core/services/usage_service.dart';
import 'package:becoming/core/services/widget_service.dart';
import 'package:becoming/core/theme/app_colors.dart';
import 'package:becoming/core/theme/app_sizes.dart';
import 'package:becoming/core/utils/day.dart';
import 'package:becoming/core/widgets/coach_avatar.dart';
import 'package:becoming/core/widgets/logo.dart';
import 'package:becoming/data/models/entry.dart';
import 'package:becoming/data/models/profile.dart';
import 'package:becoming/data/models/task.dart';
import 'package:becoming/router/app_router.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final _shot = GlobalKey();
final _app = GlobalKey();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StorageService storage;
  late MediaService media;

  setUpAll(() async {
    final folder = Directory.systemTemp.createTempSync('becoming_store');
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
    storage = await StorageService.open();
    media = await MediaService.open();
    await _fill(storage);
  });

  Future<void> save(
    WidgetTester tester,
    Widget page,
    Size size,
    String name, {
    String? route,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(size: size, disableAnimations: true),
          child: RepaintBoundary(key: _shot, child: page),
        ),
      ),
    );
    await tester.pump();
    if (route != null) {
      final inside = tester.element(
        find
            .descendant(of: find.byKey(_app), matching: find.byType(Scaffold))
            .first,
      );
      GoRouter.of(inside).go(route);
    }
    // Pictures only load outside the test's own clock.
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.runAsync(() async {
      final box =
          _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await box.toImage();
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('store/graphics/$name.png')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  final screens = [
    (
      '1-home',
      AppRoutes.home,
      'One small habit.\nEvery single day.',
      Belt.yellow.color,
    ),
    (
      '2-streak',
      AppRoutes.streak,
      'Miss a day?\nLose one, not all.',
      Belt.orange.color,
    ),
    (
      '3-belts',
      AppRoutes.progress,
      'Earn six belts,\nday by day.',
      Belt.teal.color,
    ),
    (
      '4-task',
      AppRoutes.task('2'),
      'See every day\nyou showed up.',
      Belt.yellow.color,
    ),
    (
      '5-goal',
      AppRoutes.newTask,
      'Pick a habit.\nMake it yours.',
      Belt.orange.color,
    ),
    (
      '6-reminders',
      AppRoutes.reminders,
      'A nudge\nwhen you need it.',
      Belt.teal.color,
    ),
  ];
  const devices = [
    ('screenshot', Size(390, 844)),
    ('tablet-7', Size(600, 960)),
    ('tablet-10', Size(800, 1280)),
  ];
  for (final (device, screen) in devices) {
    for (final (name, route, title, color) in screens) {
      // These two leave a tablet mostly empty.
      if (device != 'screenshot' && ['2-streak', '5-goal'].contains(name)) {
        continue;
      }
      testWidgets('$device $name', (tester) async {
        await save(
          tester,
          _Poster(
            title: title,
            color: color,
            screen: screen,
            child: BecomingApp(
              key: _app,
              storage: storage,
              media: media,
              reminders: ReminderService(),
              usage: UsageService.off(),
              widget: WidgetService(),
              api: ApiClient(),
            ),
          ),
          const Size(1080, 1920),
          '$device-$name',
          route: route,
        );
      });
    }
  }

  testWidgets('feature graphic', (tester) async {
    await save(
      tester,
      const _Feature(),
      const Size(1024, 500),
      'feature-graphic',
    );
  });

  testWidgets('icon', (tester) async {
    await save(tester, const _Icon(), const Size(512, 512), 'icon-512');
  });
}

/// Three tasks with enough days for three belts. Today is partly done.
Future<void> _fill(StorageService storage) async {
  final today = dayOf(DateTime.now());
  await storage.writeProfile(
    Profile(
      name: 'Maya',
      onboarded: true,
      lastOpenDay: dayKey(today),
      remindersOn: true,
    ).toJson(),
  );
  const samples = [
    ('1', 'Read 10 pages', 'study', 118, 'a reader', 'after dinner', true),
    ('2', 'Go for a run', 'jog', 46, 'a runner', 'before breakfast', false),
    (
      '3',
      'Cook at home',
      'cook',
      12,
      'someone who eats well',
      'at seven',
      false,
    ),
  ];
  for (final (id, name, icon, days, becoming, cue, doneToday) in samples) {
    final last = addDays(today, doneToday ? 0 : -1);
    final start = addDays(last, 1 - days);
    await storage.writeTask(
      id,
      Task(
        id: id,
        name: name,
        icon: icon,
        pathDays: 1000,
        startDay: start,
        becoming: becoming,
        cue: cue,
      ).toJson(),
    );
    for (var i = 0; i < days; i++) {
      final entry = Entry(
        taskId: id,
        day: addDays(start, i),
        // Only counted here: no picture shows a clip.
        clip: i.isEven ? 'sample.mp4' : null,
      );
      await storage.writeEntry(entry.key, entry.toJson());
    }
  }
}

class _Poster extends StatelessWidget {
  const _Poster({
    required this.title,
    required this.color,
    required this.screen,
    required this.child,
  });

  final String title;
  final Color color;

  /// The size of the phone or tablet, in points.
  final Size screen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: color,
      child: Column(
        children: [
          SizedBox(
            height: 370,
            child: Center(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.title.copyWith(
                  fontSize: 92,
                  height: 1.12,
                  color: Palette.ink,
                ),
              ),
            ),
          ),
          Container(
            width: 1472 * screen.aspectRatio + 28,
            height: 1500,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Palette.ink,
              borderRadius: BorderRadius.circular(76),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(62),
              child: FittedBox(
                child: SizedBox.fromSize(
                  size: screen,
                  child: MediaQuery(
                    data: MediaQueryData(size: screen, disableAnimations: true),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Belt.yellow.color,
    child: Row(
      children: [
        const SizedBox(width: 70),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Do it daily.\nFilm the proof.\nEarn your belt.',
                style: AppText.title.copyWith(
                  fontSize: 70,
                  height: 1.12,
                  color: Palette.ink,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  for (final belt in Belt.values)
                    Container(
                      width: 34,
                      height: 34,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        color: belt.color,
                        shape: BoxShape.circle,
                        border: Border.all(color: Palette.ink, width: 3),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const CoachAvatar(
          Pose.excited,
          belt: Belt.teal,
          width: 330,
          still: true,
        ),
        const SizedBox(width: 50),
      ],
    ),
  );
}

class _Icon extends StatelessWidget {
  const _Icon();

  /// The middle two thirds of the launcher picture, as phones show it.
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Logo.ground,
    child: ClipRect(
      child: OverflowBox(
        maxWidth: 768,
        maxHeight: 768,
        child: Image.file(
          File('tool/logo.png'),
          width: 768,
          height: 768,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.high,
        ),
      ),
    ),
  );
}
