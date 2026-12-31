import 'dart:async';
import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/logo.dart';
import '../../../core/widgets/loop.dart';
import '../../../core/widgets/page_title.dart';
import '../../../core/widgets/pressable.dart';
import '../../../router/app_router.dart';
import 'scene_page.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => ScenePage(
    top: Container(
      height: Sizes.topBar,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: Space.large),
      child: const LogoAndName(color: Palette.ink),
    ),
    // The coach stands behind the sheet, which hides its feet.
    lower: 29,
    coach: _Sign(size: MediaQuery.sizeOf(context).width.clamp(0, 440)),
    button: PillButton(
      'Get started',
      onTap: () => context.push(AppRoutes.firstQuote),
    ),
    children: [
      const SizedBox(height: Space.small),
      const PageTitle('Become someone new in 1,000 days', center: true),
      const SizedBox(height: Space.small),
      Text(
        'One small task a day.\nFilm it and earn your belts.',
        textAlign: TextAlign.center,
        style: AppText.body.copyWith(color: context.colors.sub),
      ),
    ],
  );
}

/// The coach jumps up with a sign, once, and then keeps holding it.
class _Sign extends StatefulWidget {
  const _Sign({required this.size});

  final double size;

  @override
  State<_Sign> createState() => _SignState();
}

class _SignState extends State<_Sign> {
  static const _hold = AssetImage('assets/avatars/welcome_hold.webp');

  /// A little longer than the film, which takes 3.04 seconds.
  static const _filmLength = Duration(milliseconds: 3200);

  Timer? _end;
  bool _ended = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(precacheImage(_hold, context));
  }

  @override
  void dispose() {
    _end?.cancel();
    super.dispose();
  }

  Widget _countFrames(BuildContext _, Widget film, int? frame, bool _) {
    if (frame != null) {
      _end ??= Timer(_filmLength, () => setState(() => _ended = true));
    }
    return film;
  }

  /// Leans a little to one side and then to the other.
  static Matrix4 _sway(double t) {
    final half = t * 2 % 1;
    final lean = Curves.easeInOut.transform(1 - (half * 2 - 1).abs());
    final angle = (t < .5 ? -1.6 : 1.4) * lean * math.pi / 180;
    return Matrix4.skewX(angle)
      ..multiply(Matrix4.diagonal3Values(1, 1 + .012 * lean, 1));
  }

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Your coach holding a sign: Day 1 starts today',
    child: _ended || MediaQuery.disableAnimationsOf(context)
        // The film is replaced, so it can't start again after coming back.
        ? Loop(
            duration: const Duration(milliseconds: 2600),
            alignment: const Alignment(0, .852),
            matrix: _sway,
            child: Image(
              image: _hold,
              width: widget.size,
              height: widget.size,
              excludeFromSemantics: true,
            ),
          )
        : Image.asset(
            'assets/avatars/welcome_sign.webp',
            width: widget.size,
            height: widget.size,
            gaplessPlayback: true,
            excludeFromSemantics: true,
            frameBuilder: _countFrames,
          ),
  );
}
