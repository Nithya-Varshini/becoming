import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/svg_path.dart';

/// The hills behind the coach on Today, by day or by night.
class TodayScene extends StatelessWidget {
  const TodayScene({
    super.key,
    required this.night,
    this.highSky = false,
    this.child,
  });

  final bool night;

  /// The moon and the stars stay near the top of a taller scene.
  final bool highSky;
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ScenePainter(night: night, highSky: highSky),
    child: child,
  );
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter({required this.night, required this.highSky});

  final bool night;
  final bool highSky;

  /// The size it was drawn at. The hills get wider on a wider phone, and there
  /// is more sky on a taller one.
  static const _drawn = Size(390, 344);

  static const _hills = [
    'M0 226c70-46 128-40 190-10s138 26 200-22v150H0z',
    'M0 260c88-34 150-18 214-8s122 0 176-20v112H0z',
    'M0 292c96-18 286-18 390 0v52H0z',
  ];
  static const _dayHills = [
    Color(0xFF7FC1C7),
    Color(0xFF62B0B8),
    Color(0xFF4F9AA2),
  ];
  static const _nightHills = [
    Color(0xFF2F6580),
    Color(0xFF2A6B75),
    Color(0xFF22565E),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      // Its last line is hidden, and would shine through.
      ..clipRect(Rect.fromLTWH(0, 0, size.width, size.height - 2))
      ..drawColor(
        night ? Palette.nightSky : const Color(0xFFA6D8DC),
        BlendMode.src,
      )
      ..translate(0, size.height + 8 - _drawn.height);
    final wider = size.width / _drawn.width;

    if (night) {
      final star = Paint()..color = Palette.milk;
      canvas.save();
      if (highSky) canvas.translate(0, _drawn.height - size.height - 8);
      canvas
        ..drawCircle(Offset(112 * wider, 118), 2, star)
        ..drawCircle(Offset(318 * wider, 172), 2.5, star)
        ..drawCircle(Offset(352 * wider, 140), 2, star)
        ..save()
        ..translate(-254, 66)
        ..drawPath(
          svgPath('M322 104a24 24 0 1 1-28-31a19 19 0 0 0 28 31z'),
          Paint()..color = Belt.yellow.color,
        )
        ..restore()
        ..restore();
    } else {
      final cloud = Path()
        ..addRRect(RRect.fromLTRBR(24, 180, 88, 196, const Radius.circular(8)))
        ..addRRect(
          RRect.fromLTRBR(40, 170, 72, 190, const Radius.circular(10)),
        );
      canvas
        ..drawCircle(
          Offset(334 * wider, 194),
          24,
          Paint()..color = const Color(0xFFF7E3A6),
        )
        ..drawPath(cloud, Paint()..color = const Color(0xB3FFFFFF));
    }

    canvas.scale(wider, 1);
    for (final (i, hill) in _hills.indexed) {
      canvas.drawPath(
        svgPath(hill),
        Paint()..color = (night ? _nightHills : _dayHills)[i],
      );
    }
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.night != night || old.highSky != highSky;
}
