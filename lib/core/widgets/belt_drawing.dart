import 'package:material_ui/material_ui.dart';

import '../belts.dart';
import '../theme/app_colors.dart';
import '../utils/svg_path.dart';

/// A belt lying flat, with its knot a little left of the middle.
class BeltDrawing extends StatelessWidget {
  const BeltDrawing(this.belt, {super.key, required this.width});

  /// In the list of all belts, and in a row.
  static const double long = 112;
  static const double short = 56;

  final Belt belt;
  final double width;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(width, 28), painter: _BeltPainter(belt));
}

class _BeltPainter extends CustomPainter {
  const _BeltPainter(this.belt);

  final Belt belt;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = belt.color;
    final line = Paint()
      ..color = belt == Belt.black ? AppColors.dark.ring : Palette.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round;

    final band = RRect.fromLTRBR(
      1,
      8,
      size.width - 1,
      20,
      const Radius.circular(6),
    );
    canvas
      ..drawRRect(band, fill)
      ..drawRRect(band, line)
      ..translate(size.width / 2 - 4, 14)
      ..scale(.86);
    line.strokeWidth = 2;
    for (final end in ['M2-2L20-11l4 7L4 3z', 'M2 2l16 9 3-7L4-2z']) {
      canvas
        ..drawPath(svgPath(end), fill)
        ..drawPath(svgPath(end), line);
    }
    final knot = RRect.fromLTRBR(-6, -10, 6, 10, const Radius.circular(4.5));
    canvas
      ..drawRRect(knot, fill)
      ..drawRRect(knot, line);
  }

  @override
  bool shouldRepaint(_BeltPainter old) => old.belt != belt;
}
