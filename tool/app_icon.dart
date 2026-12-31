// Draws the app icon from the logo: flutter test tool/app_icon.dart
//
// The pictures land in tool/res/, where setup.dart takes them from, and in the
// Android folder when there is one.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:becoming/core/belts.dart';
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
      final bytes = File('assets/avatars/logo.webp').readAsBytesSync();
      final codec = await ui.instantiateImageCodec(bytes);
      final logo = (await codec.getNextFrame()).image;

      for (final MapEntry(key: name, value: size) in _sizes.entries) {
        await _save('mipmap-$name/ic_launcher.png', size, (canvas, box) {
          canvas
            ..clipRRect(
              ui.RRect.fromRectAndRadius(box, ui.Radius.circular(size * .225)),
            )
            ..drawRect(box, ui.Paint()..color = Belt.yellow.color);
          _draw(canvas, logo, box);
        });
      }

      // Phones show the middle two thirds, and a little more while it moves.
      await _save('mipmap-xxxhdpi/ic_launcher_foreground.png', 432, (
        canvas,
        box,
      ) {
        final seen = box.deflate(72);
        final w = logo.width.toDouble();
        final h = logo.height.toDouble();
        // The logo is cut off below and on the right, so stretch its last
        // lines to the edge. Otherwise a gap could show there.
        _draw(
          canvas,
          logo,
          ui.Rect.fromLTRB(seen.left, seen.bottom - 1, seen.right, box.bottom),
          from: ui.Rect.fromLTWH(0, h - 2, w, 1),
        );
        // Between the outlines only the body goes on, not the eyes.
        _draw(
          canvas,
          logo,
          ui.Rect.fromLTRB(
            seen.left + seen.width * .1,
            seen.bottom - 1,
            seen.right - seen.width * .1,
            box.bottom,
          ),
          from: ui.Rect.fromLTWH(w * .5, h * .9, 1, 1),
        );
        _draw(
          canvas,
          logo,
          ui.Rect.fromLTRB(seen.right - 1, seen.top, box.right, seen.bottom),
          from: ui.Rect.fromLTWH(w - 2, 0, 1, h),
        );
        _draw(canvas, logo, seen);
      });
    });
  });
}

void _draw(ui.Canvas canvas, ui.Image logo, ui.Rect to, {ui.Rect? from}) =>
    canvas.drawImageRect(
      logo,
      from ??
          ui.Rect.fromLTWH(0, 0, logo.width.toDouble(), logo.height.toDouble()),
      to,
      ui.Paint()..filterQuality = ui.FilterQuality.medium,
    );

Future<void> _save(
  String path,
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
  for (final folder in ['tool/res', 'android/app/src/main/res']) {
    if (!Directory(folder).existsSync()) continue;
    File('$folder/$path')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  }
}
