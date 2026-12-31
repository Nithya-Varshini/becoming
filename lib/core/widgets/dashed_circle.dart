import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_sizes.dart';

/// A day that was missed.
class DashedCircle extends StatelessWidget {
  const DashedCircle({
    super.key,
    required this.size,
    this.color = const Color(0xFF7D9294),
    this.width = 2.5,
  });

  final double size;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _DashedPainter(color, width),
  );
}

class _DashedPainter extends CustomPainter {
  const _DashedPainter(this.color, this.width);

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(width / 2);
    // A dash is twice as long as the line is wide, a gap a little shorter.
    final count = (box.width * math.pi / (width * 3.6)).round();
    final step = 2 * math.pi / count;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (var i = 0; i < count; i++) {
      canvas.drawArc(box, i * step, step * .56, false, paint);
    }
  }

  @override
  bool shouldRepaint(_DashedPainter old) =>
      old.color != color || old.width != width;
}

/// The dashed edge of a card for something that isn't there yet.
class DashedEdge extends CustomPainter {
  const DashedEdge(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = Path()
      ..addRRect(Corners.card.toRRect(Offset.zero & size).deflate(1));
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final metric in edge.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += 10) {
        canvas.drawPath(metric.extractPath(at, at + 6), line);
      }
    }
  }

  @override
  bool shouldRepaint(DashedEdge old) => old.color != color;
}
