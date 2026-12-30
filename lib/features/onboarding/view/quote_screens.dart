import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/dashed_circle.dart';
import '../../../core/widgets/loop.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../router/app_router.dart';
import 'step_dots.dart';

class FirstQuoteScreen extends StatelessWidget {
  const FirstQuoteScreen({super.key});

  static const _coachWidth = 178.0;

  static Matrix4 _breathe(double t) {
    final k = Curves.easeInOut.transform(1 - (t * 2 - 1).abs());
    return Matrix4.diagonal3Values(1 - .008 * k, 1 + .02 * k, 1);
  }

  @override
  Widget build(BuildContext context) => PrecacheAvatars(
    const [
      (Pose.shock, Belt.white),
      (Pose.mShy, Belt.yellow),
      (Pose.mTired, Belt.yellow),
    ],
    child: Screen(
      color: AppColors.dark.ground,
      textColor: Palette.milk,
      children: [
        const BigTitle('“Doing a task\nfor 1,000 days\nbecomes\na lifestyle.”'),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              // The feet stand on the first row of dots.
              Padding(
                padding: const EdgeInsets.only(
                  top: _coachWidth * Coach.heightByWidth - 5,
                ),
                child: Column(
                  children: [
                    const _ThousandDays(),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Day 1', style: body(15, color: Palette.muted)),
                        Text('Day 1,000', style: body(15, color: Palette.muted)),
                      ],
                    ),
                  ],
                ),
              ),
              const Loop(
                duration: Duration(milliseconds: 2800),
                alignment: Alignment(0, .96),
                matrix: _breathe,
                child: Coach(Mood.ready, belt: Belt.white, width: _coachWidth),
              ),
            ],
          ),
        ),
        const Spacer(),
        const StepDots(0),
        PillButton(
          'Next',
          color: Palette.milk,
          textColor: Palette.ink,
          onTap: () => context.push(AppRoutes.secondQuote),
        ),
      ],
    ),
  );
}

/// A thousand dots, each in the colour of the belt worn on that day.
class _ThousandDays extends StatelessWidget {
  const _ThousandDays();

  @override
  Widget build(BuildContext context) => Semantics(
    label: '1,000 days, coloured by the belt you wear that day',
    child: const AspectRatio(
      aspectRatio: 40 / 25,
      child: CustomPaint(painter: _DotsPainter(), size: Size.infinite),
    ),
  );
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / 40;
    final paint = Paint();
    for (var i = 0; i < 1000; i++) {
      final center = Offset((i % 40 + .5) * step, (i ~/ 40 + .5) * step);
      final belt = Belt.forDays(i + 1);
      canvas.drawCircle(
        center,
        step * .37,
        paint..color = belt == Belt.black ? Palette.milk : belt.color,
      );
      if (belt == Belt.black) {
        canvas.drawCircle(center, step * .22, paint..color = Belt.black.color);
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => false;
}

class SecondQuoteScreen extends StatelessWidget {
  const SecondQuoteScreen({super.key});

  @override
  Widget build(BuildContext context) => PrecacheAvatars(
    const [(Pose.wink, Belt.white), (Pose.love, Belt.white)],
    child: Screen(
      color: Belt.teal.color,
      textColor: Palette.ink,
      children: [
        const BigTitle('“Don’t miss 2\ndays in a row.”'),
        const Spacer(),
        const Column(
          children: [
            CoachAvatar(Pose.shock, belt: Belt.white, width: 182),
            _Week(
              marks: [true, true, false, true],
              title: 'Miss one day',
              text: 'The streak goes down by one',
              avatar: CoachAvatar(Pose.mShy, belt: Belt.yellow, width: 84),
            ),
            SizedBox(height: 8),
            _Week(
              marks: [true, true, false, false],
              title: 'Miss two',
              text: 'The streak starts again',
              avatar: CoachAvatar(
                Pose.mTired,
                belt: Belt.yellow,
                width: 124,
                onDark: true,
              ),
            ),
          ],
        ),
        const Spacer(),
        const StepDots(1),
        PillButton(
          'Got it',
          color: Palette.ink,
          textColor: Palette.milk,
          onTap: () => context.push(AppRoutes.name),
        ),
      ],
    ),
  );
}

class _Week extends StatelessWidget {
  const _Week({
    required this.marks,
    required this.title,
    required this.text,
    required this.avatar,
  });

  final List<bool> marks;
  final String title;
  final String text;
  final Widget avatar;

  @override
  Widget build(BuildContext context) => Panel(
    color: Palette.ink,
    textColor: Palette.milk,
    padding: EdgeInsets.zero,
    child: Stack(
      children: [
        Positioned(right: 12, bottom: 12, child: avatar),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 146),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  for (final done in marks) ...[
                    if (done)
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Belt.yellow.color,
                        ),
                        child: const AppIcon(
                          AppIcons.check,
                          size: 19,
                          width: 2.8,
                          color: Palette.ink,
                        ),
                      )
                    else
                      const DashedCircle(size: 34),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              Text(title, style: heading(22)),
              const SizedBox(height: 2),
              Text(text, style: body(16, color: Palette.mist)),
            ],
          ),
        ),
      ],
    ),
  );
}
