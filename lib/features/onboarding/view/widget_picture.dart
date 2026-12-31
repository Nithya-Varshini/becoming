import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/svg_path.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/flame.dart';
import '../../tasks/services/widget_plan.dart';

/// What the widget looks like, in the size of its place. The real one is drawn
/// by tool/kotlin/WidgetPainter.kt, with the same numbers.
class WidgetPicture extends StatelessWidget {
  const WidgetPicture(
    this.mood, {
    super.key,
    required this.word,
    required this.count,
    required this.belt,
    required this.flame,
  });

  final WidgetMood mood;
  final String word;

  /// "1,000"
  final String count;
  final Belt belt;
  final FlameLook flame;

  /// Makes the letters smaller until they fit, with a flame [beside] them.
  static (TextStyle, double) _fit(
    String words,
    TextStyle style,
    double size,
    double room, {
    double beside = 0,
    double spacing = 0,
  }) {
    TextStyle of(double size) => style.copyWith(
      fontSize: size,
      height: 1,
      letterSpacing: spacing * size,
    );
    final painter = TextPainter(
      text: TextSpan(text: words, style: of(size)),
      textDirection: TextDirection.ltr,
    )..layout();
    final wide = painter.width + size * beside;
    painter.dispose();
    final fitting = wide > room ? size * room / wide : size;
    return (of(fitting), fitting);
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: MediaQuery.withNoTextScaling(
      child: LayoutBuilder(builder: (_, box) => _drawing(box.biggest)),
    ),
  );

  Widget _drawing(Size size) {
    final Size(width: w, height: h, shortestSide: side) = size;
    // The words get more room when it is higher than wide.
    final more = (h / w).clamp(1, 1.6) - 1;
    final room = w - side * .14;
    final (digits, digitSize) = _fit(
      count,
      AppText.title.copyWith(color: mood.text),
      side * (.21 + .17 * more),
      room,
      beside: .84,
      spacing: -.03,
    );
    final (words, wordSize) = _fit(
      word,
      AppText.name.copyWith(color: mood.text),
      side * (.09 + .045 * more),
      room,
    );
    final row = digitSize * .9;
    final space = side * .035;
    final head = row + space + wordSize;

    final pose = mood.pose;
    final ratio = pose == null ? mood.ratio : AvatarSpec.of(pose).ratio;
    final shown = (1 - mood.sink) / ratio;
    // The same for every coach, so the number stays where it is.
    final top = side * (.09 + .12 * more);
    final coach = min((h - top - head - side * .05) / shown, w / mood.part);
    final coachTop = h - coach * shown;

    return ClipRRect(
      borderRadius: BorderRadius.circular(side * .18),
      child: CustomPaint(
        painter: _Ground(mood),
        child: Stack(
          children: [
            Positioned(
              left: w / 2 - coach * mood.middle,
              top: coachTop,
              width: coach,
              height: coach / ratio,
              child: pose == null
                  ? Image.asset(
                      mood.asset!,
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.medium,
                    )
                  : CoachAvatar(
                      pose,
                      belt: belt,
                      width: coach,
                      still: true,
                      shadow: false,
                      onDark: mood.night,
                    ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: top,
              child: Column(
                spacing: space,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: digitSize * .18,
                    children: [
                      CustomPaint(
                        size: Size(row * 27 / 37, row),
                        painter: _EdgedFlame(flame),
                      ),
                      Text(count, style: digits.copyWith(height: .9)),
                    ],
                  ),
                  Text(word, style: words, maxLines: 1, softWrap: false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The colour, the hill, and at night the moon and stars.
class _Ground extends CustomPainter {
  const _Ground(this.mood);

  final WidgetMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h, shortestSide: side) = size;
    canvas.drawRect(Offset.zero & size, Paint()..color = mood.ground);
    if (mood.night) {
      final star = Paint()..color = Palette.milk;
      for (final (x, y, r) in const [
        (.9, .1, .012),
        (.8, .38, .009),
        (.93, .46, .009),
        (.09, .42, .009),
      ]) {
        canvas.drawCircle(Offset(w * x, side * y), side * r, star);
      }
      canvas
        ..save()
        ..translate(w * .08, side * .08)
        ..scale(side / 400)
        ..translate(-275, -72)
        ..drawPath(
          svgPath('M322 104a24 24 0 1 1-28-31a19 19 0 0 0 28 31z'),
          Paint()..color = Belt.yellow.color,
        )
        ..restore();
    }
    canvas
      ..save()
      ..translate(0, h - side)
      ..scale(w / 170, side / 170)
      ..drawPath(
        svgPath('M0 131C38 113 75 116 102 123c27 7 49 4 68-5V170H0z'),
        Paint()..color = mood.hill,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_Ground old) => old.mood != mood;
}

/// The flame in its own colours, with a dark edge so that it can be seen on
/// every colour.
class _EdgedFlame extends CustomPainter {
  const _EdgedFlame(this.look);

  final FlameLook look;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.height / 37)
      ..translate(0, 1)
      ..drawPath(svgPath(Flame.outside), Paint()..color = look.outer)
      ..drawPath(
        svgPath(Flame.outside),
        Paint()
          ..color = const Color(0xFF2A211B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(svgPath(Flame.inside), Paint()..color = look.core);
  }

  @override
  bool shouldRepaint(_EdgedFlame old) => old.look != look;
}
