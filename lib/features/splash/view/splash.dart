import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/svg_path.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/logo.dart';

/// Goes on from the logo that Android shows while the app starts: the hills
/// rise, and the coach jumps up. Then [child] appears.
class Splash extends StatefulWidget {
  const Splash({super.key, required this.child});

  /// Also in tool/res/values/becoming_colors.xml.
  static const sky = Color(0xFFA9D6DA);

  /// As large as in Android's own picture. Newer phones cut that one to a
  /// circle 192 wide.
  static const double logoSize = 144;

  final Widget child;

  @override
  State<Splash> createState() => _SplashState();
}

class _SplashState extends State<Splash> with TickerProviderStateMixin {
  late final _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );
  late final _leave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  );
  bool _started = false;

  @override
  void initState() {
    super.initState();
    // Android keeps its own picture until ours is loaded.
    WidgetsBinding.instance.deferFirstFrame();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    unawaited(_play(calm: MediaQuery.disableAnimationsOf(context)));
  }

  Future<void> _play({required bool calm}) async {
    try {
      await Future.wait([
        precacheImage(Logo.picture, context),
        CoachAvatar.precache(context, _Scene.coach, _Scene.belt),
      ]);
      // The avatar shows its pictures one frame later.
      await WidgetsBinding.instance.endOfFrame;
      await WidgetsBinding.instance.endOfFrame;
    } finally {
      WidgetsBinding.instance.allowFirstFrame();
    }
    if (!mounted) return;
    if (calm) {
      _enter.value = 1;
    } else {
      await _enter.forward().orCancel.catchError((_) {});
    }
    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;
    // The first screen is built now, so its own animations can be seen.
    setState(() {});
    await _leave.forward().orCancel.catchError((_) {});
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _enter.dispose();
    _leave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      if (_enter.isCompleted) widget.child,
      if (!_leave.isCompleted)
        FadeTransition(
          key: const ValueKey('splash'),
          opacity: ReverseAnimation(_leave),
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.dark,
            child: Material(color: Splash.sky, child: _Scene(_enter)),
          ),
        ),
    ],
  );
}

class _Scene extends StatelessWidget {
  const _Scene(this.move);

  static const coach = Pose.happy;
  static const belt = Belt.yellow;

  final Animation<double> move;

  static double _part(double t, double from, double to, Curve curve) =>
      curve.transform(((t - from) / (to - from)).clamp(0, 1));

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final size = box.biggest;
      final wide = [310.0, size.width * .8, size.height * .4].reduce(math.min);
      final high = wide / AvatarSpec.of(coach).ratio;
      return AnimatedBuilder(
        animation: move,
        builder: (context, _) {
          final t = move.value;
          final gone = _part(t, .05, .35, Curves.easeIn);
          final jump = _part(t, .3, .85, Curves.easeOutBack);
          final words = _part(t, .6, 1, Curves.easeOut);
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _HillsPainter(_part(t, 0, .7, Curves.easeOutCubic)),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: size.height * .15 + 16 * (1 - words),
                child: Opacity(opacity: words, child: const _Name()),
              ),
              // Comes up from below the edge.
              Positioned(
                left: (size.width - wide) / 2,
                bottom: 78 - (high + 78) * (1 - jump),
                child: CoachAvatar(
                  coach,
                  belt: belt,
                  width: wide,
                  popIn: false,
                  shadow: false,
                ),
              ),
              Center(
                child: Opacity(
                  opacity: 1 - gone,
                  child: Transform.scale(
                    scale: 1 - .3 * gone,
                    child: const Logo(size: Splash.logoSize),
                  ),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

class _Name extends StatelessWidget {
  const _Name();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Space.large),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        spacing: Space.small,
        children: [
          Text('Becoming', style: AppText.big.copyWith(color: Palette.ink)),
          Text(
            'One small task a day',
            style: AppText.name.copyWith(color: Palette.night),
          ),
        ],
      ),
    ),
  );
}

class _HillsPainter extends CustomPainter {
  const _HillsPainter(this.risen);

  /// From 0, below the edge, to 1.
  final double risen;

  /// Drawn 390 wide and 344 high, standing on the bottom edge.
  static const _hills = [
    ('M0 60C70 0 140 10 210 48s120 30 180-20V344H0z', Color(0xFF7FBFC5)),
    ('M0 140C90 90 180 110 250 140s100 14 140-6V344H0z', Color(0xFF4F9CA5)),
    ('M0 224C110 190 250 190 390 230V344H0z', Color(0xFF26796F)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawCircle(
        Offset(size.width * .82, size.height * (.36 + .2 * (1 - risen))),
        38,
        Paint()..color = const Color(0xFFF7E3A6).withValues(alpha: risen),
      );
    for (final (i, (hill, color)) in _hills.indexed) {
      canvas
        ..save()
        // The ones in front come from further down.
        ..translate(0, size.height - 344 + (1 - risen) * (344 + i * 90))
        ..scale(size.width / 390, 1)
        ..drawPath(svgPath(hill), Paint()..color = color)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_HillsPainter old) => old.risen != risen;
}
