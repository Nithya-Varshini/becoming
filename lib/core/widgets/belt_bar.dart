import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../belts.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// The way from this belt to the next, with a knot that moves every day.
class BeltBar extends StatelessWidget {
  const BeltBar({
    super.key,
    required this.days,
    this.thickness = 14,
    this.track = Palette.track,
  });

  /// Finished days of the task.
  final int days;
  final double thickness;

  /// The colour of the part still to go.
  final Color track;

  @override
  Widget build(BuildContext context) {
    final belt = Belt.forDays(days);
    final next = belt.next;
    return Semantics(
      label: next == null
          ? 'Black belt'
          : '${belt.label} belt, ${next.day - days} days to ${next.label.toLowerCase()}',
      child: CustomPaint(
        size: const Size(double.infinity, 26),
        painter: _BarPainter(belt, Belt.progress(days), thickness, track),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter(this.belt, this.progress, this.h, this.track);

  final Belt belt;
  final double progress;
  final double h;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    const y = 13.0;
    canvas.drawRRect(_pill(0, y, w, h), Paint()..color = track);
    final next = belt.next;
    if (next != null) {
      final center = Offset(w - h / 2, y);
      canvas.drawCircle(center, h / 2 - 3, Paint()..color = next.color);
      if (next == Belt.black) _outline(canvas, center, h / 2 - 3);
    }
    final end = math.max(14.0, (w - h) * progress);
    canvas.drawRRect(_pill(2, y, end - 2, h - 4), Paint()..color = belt.color);
    _knot(canvas, end, y, belt, .86);
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.belt != belt || old.progress != progress || old.h != h || old.track != track;
}

/// All five steps to 1,000 days.
class BeltStages extends StatelessWidget {
  const BeltStages({super.key, required this.days});

  final int days;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$days days on the way to 1,000',
    child: CustomPaint(
      size: const Size(double.infinity, 46),
      painter: _StagesPainter(days, body(13, color: Palette.ink, weight: FontWeight.w600)),
    ),
  );
}

class _StagesPainter extends CustomPainter {
  const _StagesPainter(this.days, this.style);

  final int days;
  final TextStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 4.0, y = 14.0, h = 16.0;
    final part = (size.width - gap * 4) / 5;
    double? knotX;
    Belt? knotBelt;

    for (var i = 0; i < 5; i++) {
      final belt = Belt.values[i];
      final x = i * (part + gap);
      final start = i == 0 ? 0 : belt.day;
      final p = ((days - start) / (belt.next!.day - start)).clamp(0.0, 1.0);
      canvas.drawRRect(_pill(x, y, part, h), Paint()..color = Palette.track);
      if (p >= 1) {
        canvas.drawRRect(_pill(x + 2, y, part - 4, h - 4), Paint()..color = belt.color);
      } else if (p > 0 || days == start) {
        final w = math.max(12.0, (part - 6) * p);
        canvas.drawRRect(_pill(x + 2, y, w, h - 4), Paint()..color = belt.color);
        knotX = x + w;
        knotBelt = belt;
      } else {
        canvas.drawCircle(Offset(x + h / 2, y), 4, Paint()..color = belt.color);
      }
    }
    if (knotX != null && knotBelt != null) _knot(canvas, knotX, y, knotBelt, .95);

    const labels = ['1', '7', '30', '100', '365', '1,000'];
    for (var i = 0; i < 6; i++) {
      final text = TextPainter(
        text: TextSpan(text: labels[i], style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = i == 5 ? size.width - text.width : i * (part + gap);
      text.paint(canvas, Offset(x, 28));
      text.dispose();
    }
  }

  @override
  bool shouldRepaint(_StagesPainter old) => old.days != days;
}

RRect _pill(double x, double centerY, double w, double h) => RRect.fromRectAndRadius(
  Rect.fromLTWH(x, centerY - h / 2, w, h),
  Radius.circular(h / 2),
);

void _outline(Canvas canvas, Offset center, double r) => canvas.drawCircle(
  center,
  r,
  Paint()
    ..color = Palette.milk
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5,
);

void _knot(Canvas canvas, double x, double y, Belt belt, double scale) {
  final fill = Paint()..color = belt.color;
  final line = Paint()
    ..color = belt == Belt.black ? Palette.milk : Palette.track
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..strokeJoin = StrokeJoin.round;
  final up = Path()
    ..moveTo(2, -2)
    ..lineTo(20, -11)
    ..lineTo(24, -4)
    ..lineTo(4, 3)
    ..close();
  final down = Path()
    ..moveTo(2, 2)
    ..lineTo(18, 11)
    ..lineTo(21, 4)
    ..lineTo(4, -2)
    ..close();
  final middle = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-6, -10, 12, 20),
    const Radius.circular(4.5),
  );
  canvas
    ..save()
    ..translate(x, y)
    ..scale(scale)
    ..drawPath(up, fill)
    ..drawPath(up, line)
    ..drawPath(down, fill)
    ..drawPath(down, line)
    ..drawRRect(middle, fill)
    ..drawRRect(middle, line)
    ..restore();
}
