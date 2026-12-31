// Cuts the app icon and the logo in the app out of tool/logo.png:
// flutter test tool/app_icon.dart
//
// That picture is tool/logo.svg, 1152 wide, without its background. The icon is
// the middle two thirds. The rest shows when a launcher moves the picture.
//
// The pictures land in tool/res/, where setup.dart takes them from, and in the
// Android folder when there is one.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:becoming/core/widgets/logo.dart';
import 'package:becoming/features/splash/view/splash.dart';
import 'package:flutter_test/flutter_test.dart';

const _sizes = {
  'mdpi': 48,
  'hdpi': 72,
  'xhdpi': 96,
  'xxhdpi': 144,
  'xxxhdpi': 192,
};

void main() {
  testWidgets('app icon', (tester) async {
    await tester.runAsync(() async {
      final bytes = File('tool/logo.png').readAsBytesSync();
      final codec = await ui.instantiateImageCodec(bytes);
      final logo = (await codec.getNextFrame()).image;
      final whole =
          ui.Offset.zero &
          ui.Size(logo.width.toDouble(), logo.height.toDouble());
      final middle = whole.deflate(whole.width / 6);

      void tile(ui.Canvas canvas, ui.Rect box) {
        final corner = ui.Radius.circular(box.width * Logo.corner);
        canvas
          ..clipRRect(ui.RRect.fromRectAndRadius(box, corner))
          ..drawRect(box, ui.Paint()..color = Logo.ground);
        _draw(canvas, logo, middle, box);
      }

      for (final MapEntry(key: name, value: size) in _sizes.entries) {
        _saveResource(
          'mipmap-$name/ic_launcher.png',
          await _picture(size, tile),
        );
      }
      // Android shows this one 288 wide while the app starts.
      _saveResource(
        'drawable-nodpi/splash_logo.png',
        await _picture(
          288 * 3,
          (canvas, box) => tile(
            canvas,
            ui.Rect.fromCircle(
              center: box.center,
              radius: Splash.logoSize * 3 / 2,
            ),
          ),
        ),
      );
      _saveResource(
        'mipmap-xxxhdpi/ic_launcher_foreground.png',
        await _picture(432, (canvas, box) => _draw(canvas, logo, whole, box)),
      );
      File('assets/avatars/logo.png').writeAsBytesSync(
        await _picture(512, (canvas, box) => _draw(canvas, logo, middle, box)),
      );
    });
  });
}

void _draw(ui.Canvas canvas, ui.Image logo, ui.Rect from, ui.Rect to) =>
    canvas.drawImageRect(
      logo,
      from,
      to,
      ui.Paint()..filterQuality = ui.FilterQuality.medium,
    );

Future<List<int>> _picture(
  int size,
  void Function(ui.Canvas canvas, ui.Rect box) draw,
) async {
  final recorder = ui.PictureRecorder();
  draw(
    ui.Canvas(recorder),
    ui.Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
  );
  final image = await recorder.endRecording().toImage(size, size);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

void _saveResource(String path, List<int> png) {
  for (final folder in ['tool/res', 'android/app/src/main/res']) {
    if (!Directory(folder).existsSync()) continue;
    File('$folder/$path')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(png);
  }
}
