import 'package:material_ui/material_ui.dart';

import '../utils/svg_path.dart';

/// The app's own line icons, drawn on a 24 by 24 grid.
abstract final class AppIcons {
  static const camera =
      'M3 8.5a2.5 2.5 0 0 1 2.5-2.5h7a2.5 2.5 0 0 1 2.5 2.5v7a2.5 2.5 0 0 1-2.5 2.5h-7A2.5 2.5 0 0 1 3 15.5zM15 11l6-3.5v9L15 13';
  static const check = 'M5 12.5l4.5 4.5L19 7.5';
  static const back = 'M14.5 5l-7 7 7 7';
  static const next = 'M9.5 5l7 7-7 7';
  static const plus = 'M12 5v14M5 12h14';
  static const minus = 'M5 12h14';
  static const close = 'M6 6l12 12M18 6L6 18';
  static const home = 'M4 11l8-7 8 7v8.5H4z';
  static const play = 'M8 5l11 7-11 7z';
  static const film = 'M4 5h16v14H4zM10 9l5 3-5 3z';
  static const belt =
      'M3 8c6 1.5 12 1.5 18 0v4c-6 1.5-12 1.5-18 0zM10.5 12.5L8 19M13.5 12.5L16 19';
  static const person =
      'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4.5 20c.8-4 3.8-6 7.5-6c3.7 0 6.7 2 7.5 6';
  static const menu = 'M5 8h14M5 12h14M5 16h14';
  static const pencil = 'M5 19l1-4L16 5l3 3L9 18zM14 7l3 3';
  static const album =
      'M4 6h16v13H4zM4 16l5-5 4 4 2-2 5 5M16 10a1 1 0 1 0 0-2 1 1 0 0 0 0 2z';
  static const flip =
      'M4 9a5 5 0 0 1 5-5h6a5 5 0 0 1 5 5M20 15a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5M17 6.5l3 3 3-3M7 17.5l-3-3-3 3';
  static const down = 'M12 4v11M8 11l4 4 4-4M5 19h14';
  static const timer =
      'M12 8.5v4.5l3 2M12 21a8 8 0 1 0 0-16 8 8 0 0 0 0 16zM9.5 2.5h5';
  static const ghost = 'M4 4h11v11H4zM9 9h11v11H9z';
}

class AppIcon extends StatelessWidget {
  const AppIcon(
    this.path, {
    super.key,
    this.size = 24,
    this.color,
    this.width = 2,
  });

  final String path;
  final double size;
  final Color? color;
  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _IconPainter(
      path,
      color ?? DefaultTextStyle.of(context).style.color ?? Colors.black,
      width,
    ),
  );
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.path, this.color, this.width);

  final String path;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    canvas.drawPath(
      svgPath(path),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.path != path || old.color != color || old.width != width;
}

/// The filled triangle on a play button.
class PlayMark extends StatelessWidget {
  const PlayMark({super.key, required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _PlayPainter(color));
}

class _PlayPainter extends CustomPainter {
  const _PlayPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final shape = svgPath('M7 4l14 8-14 8z');
    canvas
      ..drawPath(shape, Paint()..color = color)
      ..drawPath(
        shape,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(_PlayPainter old) => old.color != color;
}
