import 'dart:io';
import 'dart:ui' as ui;

import 'package:becoming/core/services/media_service.dart';
import 'package:becoming/core/services/permission_service.dart';
import 'package:becoming/data/models/clip_filter.dart';
import 'package:becoming/data/models/entry.dart';
import 'package:becoming/data/models/profile.dart';
import 'package:becoming/features/editor/view/editor_screen.dart';
import 'package:becoming/features/home/view/done_screen.dart';
import 'package:becoming/features/home/view/home_screen.dart';
import 'package:becoming/features/recorder/bloc/recorder_bloc.dart';
import 'package:becoming/features/recorder/services/recorder_service.dart';
import 'package:becoming/router/app_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support.dart';

class _Camera extends RecorderService {
  final log = <String>[];

  @override
  Future<void> open({required bool microphone}) async => log.add('open');

  @override
  Future<void> close() async => log.add('close');

  @override
  Future<void> start() async => log.add('start');

  @override
  Future<String> stop() async {
    log.add('stop');
    return 'clip.mp4';
  }

  @override
  Future<String> takePhoto() async {
    log.add('photo');
    return 'photo.jpg';
  }
}

class _Allowed extends PermissionService {
  const _Allowed();

  @override
  Future<({CameraAccess camera, bool microphone})> askToFilm() async =>
      (camera: CameraAccess.granted, microphone: true);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MediaService media;
  late File picture;
  setUpAll(() async {
    media = await loadApp();
    picture = media.file('from_camera.png')
      ..writeAsBytesSync(
        File('assets/coach/ready_white.webp').readAsBytesSync(),
      );
  });

  Future<(RecorderBloc, _Camera)> open(WidgetTester tester) async {
    final camera = _Camera();
    final bloc = RecorderBloc(camera, const _Allowed(), media)
      ..add(const RecorderOpened());
    addTearDown(bloc.close);
    await tester.pump();
    await tester.pump();
    expect(bloc.state.status, RecorderStatus.ready);
    return (bloc, camera);
  }

  testWidgets('a photo is taken at once, and can be taken again', (
    tester,
  ) async {
    final (bloc, camera) = await open(tester);
    const shutter = RecorderShutterPressed(timer: 0, kind: ClipKind.photo);
    bloc.add(shutter);
    await tester.pump();
    expect(bloc.state.status, RecorderStatus.taken);
    expect(bloc.state.path, 'photo.jpg');
    expect(bloc.state.kind, ClipKind.photo);

    bloc.add(shutter);
    await tester.pump();
    await tester.pump();
    expect(camera.log.where((e) => e == 'photo'), hasLength(2));
    expect(camera.log, isNot(contains('start')));
  });

  testWidgets('the timer counts down, then films, then stops by itself', (
    tester,
  ) async {
    final (bloc, camera) = await open(tester);
    bloc.add(const RecorderShutterPressed(timer: 5, kind: ClipKind.video));
    await tester.pump();
    expect(bloc.state.countdown, 5);
    await tester.pump(const Duration(seconds: 1));
    expect(bloc.state.countdown, 4);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(bloc.state.status, RecorderStatus.filming);
    await tester.pump(RecorderBloc.maxLength);
    await tester.pump();
    expect(bloc.state.status, RecorderStatus.taken);
    expect(camera.log, containsAllInOrder(['start', 'stop']));
  });

  testWidgets('a photo is kept with its filter, and finishes the day', (
    tester,
  ) async {
    final storage = await startApp(tester, media, tasks: [sample(0, 11)]);
    GoRouter.of(tester.element(find.byType(HomeScreen))).push(
      AppRoutes.editor,
      extra: EditorArgs(
        taskId: '0',
        path: picture.path,
        kind: ClipKind.photo,
        fromAlbum: false,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Day 12'), findsOneWidget);
    expect(find.text('Trim'), findsNothing);
    await tester.tap(find.text('Warm'));
    await tester.pump();
    await tester.tap(find.text('Keep it'));
    // Reading and writing files needs real time between the frames.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
    }
    expect(find.byType(DoneScreen), findsOneWidget);

    final saved = Entry.fromJson(
      storage.readEntries().singleWhere((e) => e['day'] == asha.lastOpenDay),
    );
    expect(saved.isPhoto, isTrue);
    expect(media.file(saved.clip!).existsSync(), isTrue);
    expect(media.file(saved.thumb!).existsSync(), isTrue);
  });

  test('a photo without a filter is copied as it is', () async {
    final saved = await media.savePhoto(
      sourcePath: picture.path,
      name: 'plain',
      filter: ClipFilter.original,
    );
    expect(media.file(saved.clip).readAsBytesSync(), picture.readAsBytesSync());
    final small = await ui.instantiateImageCodec(
      media.file(saved.thumb!).readAsBytesSync(),
    );
    expect((await small.getNextFrame()).image.width, lessThanOrEqualTo(480));
  });

  test('clips and settings saved before still open', () {
    final entry = Entry.fromJson(const {
      'taskId': '0',
      'day': '2026-12-01',
      'clip': 'a.mp4',
      'thumb': 'a.jpg',
      'note': '',
    });
    expect(entry.kind, ClipKind.video);
    final profile = Profile.fromJson(
      {...asha.toJson(), 'countdown': true}..remove('timer'),
    );
    expect(profile.timer, 0);
  });
}
