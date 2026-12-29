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
  static const close = 'M6 6l12 12M18 6L6 18';
  static const home = 'M4 11l8-7 8 7v8.5H4z';
  static const film = 'M4 5h16v14H4zM10 9l5 3-5 3z';
  static const belt =
      'M3 8c6 1.5 12 1.5 18 0v4c-6 1.5-12 1.5-18 0zM10.5 12.5L8 19M13.5 12.5L16 19';
  static const person =
      'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM4.5 20c.8-4 3.8-6 7.5-6c3.7 0 6.7 2 7.5 6';
  static const menu = 'M5 8h14M5 12h14M5 16h14';
  static const pencil = 'M5 19l1-4L16 5l3 3L9 18zM14 7l3 3';
  static const album =
      'M4 6h16v13H4zM4 16l5-5 4 4 2-2 5 5M16 10a1 1 0 1 0 0-2 1 1 0 0 0 0 2z';
  static const flip = 'M5 12a7 7 0 1 1 2 5M5 18v-5h5';
  static const down = 'M12 4v11M8 11l4 4 4-4M5 19h14';
  static const timer = 'M12 21a8 8 0 1 0 0-16 8 8 0 0 0 0 16zM12 9v4l2.5 2M9.5 2.5h5';
  static const ghost = 'M4 4h11v11H4zM9 9h11v11H9z';
}

/// Task pictures, drawn on a 48 by 48 grid.
const taskIconPaths = {
  'drop': 'M24 7c7 10 12 14 12 21a12 12 0 0 1-24 0c0-7 5-11 12-21z',
  'shoe':
      'M6 32V17l7 4 6-6 8 10 11 3c4 1 5 3 5 6v2H6zM20 22l4-3M25 27l4-3',
  'book':
      'M24 14c-4-4-10-4-17-3v25c7-1 13-1 17 3 4-4 10-4 17-3V11c-7-1-13-1-17 3zM24 14v25',
  'pencil': 'M10 38l3-11L32 8l8 8-19 19zM27 13l8 8',
  'moon': 'M37 29A15 15 0 1 1 20 10a12 12 0 0 0 17 19z',
  'note':
      'M18 35V12l20-4v23M18 35a5 5 0 1 1-10 0 5 5 0 0 1 10 0zM38 31a5 5 0 1 1-10 0 5 5 0 0 1 10 0z',
};

class AppIcon extends StatelessWidget {
  const AppIcon(this.path, {super.key, this.size = 24, this.color, this.width = 1.9})
    : grid = 24;

  AppIcon.task(String name, {super.key, this.size = 32, this.color})
    : path = taskIconPaths[name] ?? taskIconPaths['drop']!,
      width = 3,
      grid = 48;

  final String path;
  final double size;
  final Color? color;
  final double width;
  final double grid;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _IconPainter(
      path,
      color ?? DefaultTextStyle.of(context).style.color ?? Colors.black,
      width,
      grid,
    ),
  );
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.path, this.color, this.width, this.grid);

  final String path;
  final Color color;
  final double width;
  final double grid;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / grid);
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
