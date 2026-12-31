import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../belts.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../utils/day.dart';

/// The way from this belt to the next, with a knot that moves every day.
class BeltBar extends StatelessWidget {
  const BeltBar({
    super.key,
    required this.days,
    this.thickness = 16,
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
      old.belt != belt ||
      old.progress != progress ||
      old.h != h ||
      old.track != track;
}

/// All five steps to 1,000 days, each with the day it starts.
class BeltStages extends StatelessWidget {
  const BeltStages({super.key, required this.days});

  final int days;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${withComma(days)} days on the way to 1,000',
    excludeSemantics: true,
    child: Row(
      spacing: Space.tiny,
      children: [
        for (final belt in Belt.values.take(5))
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.small,
              children: [
                CustomPaint(
                  size: const Size(double.infinity, _StagePainter.height),
                  painter: _StagePainter(belt, days),
                ),
                Text(
                  '${belt.day}',
                  maxLines: 1,
                  style: AppText.label.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class _StagePainter extends CustomPainter {
  const _StagePainter(this.belt, this.days);

  static const double height = 16;

  final Belt belt;
  final int days;

  @override
  void paint(Canvas canvas, Size size) {
    const y = height / 2;
    final color = Paint()..color = belt.color;
    canvas.drawRRect(
      _pill(0, y, size.width, height),
      Paint()..color = Palette.track,
    );
    if (Belt.forDays(days).index < belt.index) {
      canvas.drawCircle(const Offset(y, y), 4, color);
      return;
    }
    final now = Belt.forDays(days) == belt;
    final part = now ? Belt.progress(days) : 1.0;
    final width = (size.width - 4) * part;
    if (width > 0) canvas.drawRRect(_pill(2, y, width, height - 4), color);
    if (now) _knot(canvas, width, y, belt, .92);
  }

  @override
  bool shouldRepaint(_StagePainter old) => old.days != days || old.belt != belt;
}

RRect _pill(double x, double centerY, double w, double h) =>
    RRect.fromRectAndRadius(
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
