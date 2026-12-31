import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../avatar/avatar_spec.dart';
import '../belts.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import 'coach_avatar.dart';

/// The coach slides in from the left and then explains the page.
class CoachSays extends StatefulWidget {
  const CoachSays(
    this.text, {
    super.key,
    required this.pose,
    required this.width,
    this.belt = Belt.white,
  });

  final String text;
  final Pose pose;

  /// The width of the avatar.
  final double width;
  final Belt belt;

  @override
  State<CoachSays> createState() => _CoachSaysState();
}

class _CoachSaysState extends State<CoachSays>
    with SingleTickerProviderStateMixin {
  static const _all = 760;

  late final _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _all),
  );
  late final _coach = CurvedAnimation(
    parent: _move,
    curve: const Interval(0, 550 / _all, curve: Cubic(.2, .9, .3, 1.15)),
  );
  late final _bubble = CurvedAnimation(
    parent: _move,
    curve: const Interval(420 / _all, 1, curve: Cubic(.2, .9, .3, 1.25)),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _move.value = 1;
    } else if (_move.isDismissed) {
      _move.forward();
    }
  }

  @override
  void dispose() {
    _coach.dispose();
    _bubble.dispose();
    _move.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AnimatedBuilder(
        animation: _coach,
        builder: (_, child) => Transform.translate(
          offset: Offset(-140 * (1 - _coach.value), 0),
          child: Transform.rotate(
            angle: -10 * (1 - _coach.value) * math.pi / 180,
            child: child,
          ),
        ),
        // The avatar has some air around it, so its box starts a little
        // outside the margin.
        child: SizedBox(
          width: Sizes.coachBox - Space.small,
          height: Sizes.coachBox,
          child: OverflowBox(
            maxWidth: Sizes.coachBox,
            alignment: Alignment.centerRight,
            child: SizedBox(
              width: Sizes.coachBox,
              child: Center(
                child: CoachAvatar(
                  widget.pose,
                  belt: widget.belt,
                  width: widget.width,
                  popIn: false,
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: Space.medium),
      Expanded(
        child: AnimatedBuilder(
          animation: _bubble,
          builder: (_, child) => Opacity(
            opacity: _bubble.value.clamp(0, 1),
            child: Transform.scale(
              scale: .6 + .4 * _bubble.value,
              alignment: const Alignment(-1, .4),
              child: child,
            ),
          ),
          child: _SideBubble(widget.text),
        ),
      ),
    ],
  );
}

/// The bubble next to the coach, with a corner that points at it.
class _SideBubble extends StatelessWidget {
  const _SideBubble(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -6,
          top: 0,
          bottom: 0,
          child: Center(
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: c.tile,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: Space.large,
            vertical: Space.medium,
          ),
          decoration: BoxDecoration(color: c.tile, borderRadius: Corners.inner),
          child: Text(
            text,
            style: AppText.detail.copyWith(
              color: c.text,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

/// The white bubble above the coach.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble(this.text, {super.key, this.small = false});

  final String text;

  /// On Today, where the coach is smaller too.
  final bool small;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: Sizes.bubble),
    padding: small
        ? const EdgeInsets.symmetric(
            horizontal: Space.large,
            vertical: Space.small,
          )
        : const EdgeInsets.symmetric(
            horizontal: Space.bigCard,
            vertical: Space.medium,
          ),
    decoration: BoxDecoration(
      color: AppColors.light.tile,
      borderRadius: Corners.card,
    ),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: (small ? AppText.detail : AppText.body).copyWith(
        color: Palette.ink,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
