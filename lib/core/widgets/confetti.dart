import 'package:material_ui/material_ui.dart';

import '../belts.dart';
import '../theme/app_colors.dart';

/// Small pieces of paper that fall all the time. Nothing when the phone asks
/// for less movement.
class Confetti extends StatefulWidget {
  const Confetti({super.key});

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _ConfettiState extends State<Confetti>
    with SingleTickerProviderStateMixin {
  /// Counts seconds. Long enough that nobody sees it start over.
  late final _time = AnimationController.unbounded(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _time.stop();
    } else if (!_time.isAnimating) {
      _time
        ..value = 0
        ..animateTo(3600, duration: const Duration(hours: 1));
    }
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? const SizedBox()
      : RepaintBoundary(
          child: ClipRect(child: CustomPaint(painter: _Paper(_time))),
        );
}

class _Paper extends CustomPainter {
  _Paper(this.time) : super(repaint: time);

  final Animation<double> time;

  static final _colors = [
    Palette.milk,
    Belt.yellow.color,
    Belt.teal.color,
    Palette.ink,
  ];
  static const _sizes = [Size(8, 14), Size(11, 11), Size(14, 8)];

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 22; i++) {
      // Each piece has its own speed and starts at another moment.
      final seconds = 3 + .4 * (i % 5);
      final t = (time.value + (-.3 * i) % 4) / seconds % 1;
      final piece = _sizes[i % 3];
      canvas
        ..save()
        ..translate(
          (6 + i % 7 * 53 + i ~/ 7) / 390 * size.width + piece.width / 2,
          -24 + (size.height + 24) * t + piece.height / 2,
        )
        ..rotate(9.08 * t)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: piece.width,
              height: piece.height,
            ),
            const Radius.circular(3),
          ),
          Paint()..color = _colors[i % 4].withValues(alpha: 1 - .8 * t),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Paper old) => false;
}
