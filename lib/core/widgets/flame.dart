import 'package:material_ui/material_ui.dart';

import '../belts.dart';
import '../services/streak_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/svg_path.dart';
import 'pressable.dart';

/// Grey: nothing done today. Yellow: a task is done.
/// Yellow with blue: 60 days or more.
enum FlameLook {
  grey(Palette.greyFlame, Palette.greyFlameCore),
  yellow(Color(0xFFF7CD52), Palette.flameCore),
  blue(Color(0xFFF7CD52), Palette.blue);

  const FlameLook(this.outer, this.core);

  final Color outer;
  final Color core;

  static FlameLook of(Streak s) => s.isBlue
      ? blue
      : s.litToday
      ? yellow
      : grey;
}

const _outer =
    'M15.5 1.2c.6 6.3 11.5 10.6 11.5 21.3a11 11 0 0 1-22 0c0-5.2 2.6-8.2 4.3-11.4c.8 2.7 1.9 4 3.7 4.7c-.6-5 .4-10.4 2.5-14.6z';
const _core =
    'M16.3 17.2c.7 3.3 5.2 5 5.2 9.9a5.4 5.4 0 0 1-10.8 0c0-2.9 1.5-4.5 2.5-6c.6 1.3 1.3 1.9 2.3 2.2c-.2-2.2 0-4.2 .8-6.1z';

class Flame extends StatelessWidget {
  const Flame(this.look, {super.key, this.size = 26});

  final FlameLook look;

  /// The height.
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(size * .8, size),
    painter: _FlamePainter(look),
  );
}

class _FlamePainter extends CustomPainter {
  const _FlamePainter(this.look);

  final FlameLook look;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.height / 35;
    canvas.translate((size.width - 32 * scale) / 2, 0);
    canvas.scale(scale);
    canvas.drawPath(svgPath(_outer), Paint()..color = look.outer);
    canvas.drawPath(svgPath(_core), Paint()..color = look.core);
  }

  @override
  bool shouldRepaint(_FlamePainter old) => old.look != look;
}

/// A large flame that moves a little.
class LivingFlame extends StatefulWidget {
  const LivingFlame(this.look, {super.key, required this.size});

  final FlameLook look;
  final double size;

  @override
  State<LivingFlame> createState() => _LivingFlameState();
}

class _LivingFlameState extends State<LivingFlame>
    with SingleTickerProviderStateMixin {
  late final _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _move.stop();
    } else if (!_move.isAnimating) {
      _move.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _move,
    builder: (context, child) {
      final t = Curves.easeInOut.transform(_move.value);
      return Transform.scale(
        alignment: const Alignment(0, .8),
        scaleX: 1 - .04 * t,
        scaleY: 1 + .05 * t,
        child: child,
      );
    },
    child: Flame(widget.look, size: widget.size),
  );
}

/// The streak at the top of the main pages. It pops when it lights up.
class StreakChip extends StatelessWidget {
  const StreakChip(
    this.streak, {
    super.key,
    this.onTap,
    this.large = true,
    this.color,
  });

  final Streak streak;
  final VoidCallback? onTap;
  final bool large;

  /// Follows dark and light mode when it isn't given.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final look = FlameLook.of(streak);
    return Pressable(
      onTap: onTap,
      label: 'Streak, ${streak.count} days in a row',
      child: Container(
        height: 50,
        padding: const EdgeInsets.only(left: 12, right: 16),
        decoration: BoxDecoration(
          color:
              color ??
              (Theme.of(context).brightness == Brightness.dark
                  ? Palette.chip
                  : Palette.ink),
          borderRadius: BorderRadius.circular(25),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              switchInCurve: Curves.elasticOut,
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: SizedBox(
                key: ValueKey(look),
                width: 24,
                child: Center(child: Flame(look, size: 26)),
              ),
            ),
            const SizedBox(width: 7),
            Text(
              '${streak.count}',
              style: heading(
                large ? 25 : 21,
                weight: FontWeight.w700,
                color: streak.litToday ? Belt.yellow.color : Palette.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
