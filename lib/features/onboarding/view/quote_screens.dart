import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/dashed_circle.dart';
import '../../../core/widgets/loop.dart';
import '../../../core/widgets/page_title.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../core/widgets/task_row.dart';
import '../../../router/app_router.dart';

class FirstQuoteScreen extends StatelessWidget {
  const FirstQuoteScreen({super.key});

  static const _coachWidth = 224.0;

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
    child: AppPage(
      top: TopBar('', onBack: () => context.pop()),
      gap: Space.section,
      buttons: [
        PillButton('Next', onTap: () => context.push(AppRoutes.secondQuote)),
      ],
      children: [
        const PageTitle('“Doing a task for 1,000 days becomes a lifestyle.”'),
        const Spacer(),
        Stack(
          alignment: Alignment.topCenter,
          children: [
            // The feet stand on the first row of dots.
            Padding(
              padding: const EdgeInsets.only(
                top: _coachWidth * _FirstCoach.heightByWidth - Space.tiny,
              ),
              child: Column(
                spacing: Space.medium,
                children: [
                  const _ThousandDays(),
                  DefaultTextStyle.merge(
                    style: AppText.detail.copyWith(color: context.colors.sub),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [Text('Day 1'), Text('Day 1,000')],
                    ),
                  ),
                ],
              ),
            ),
            const Loop(
              duration: Duration(milliseconds: 2800),
              alignment: Alignment(0, .96),
              matrix: _breathe,
              child: _FirstCoach(width: _coachWidth),
            ),
          ],
        ),
      ],
    ),
  );
}

/// The coach as it was drawn first. It has no moving parts of its own.
class _FirstCoach extends StatelessWidget {
  const _FirstCoach({required this.width});

  static const heightByWidth = 527 / 500;

  final double width;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/coach/ready_white.webp',
    width: width,
    height: width * heightByWidth,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}

/// A thousand dots, each in the colour of the belt worn on that day.
class _ThousandDays extends StatelessWidget {
  const _ThousandDays();

  @override
  Widget build(BuildContext context) => Semantics(
    label: '1,000 days, coloured by the belt you wear that day',
    child: AspectRatio(
      aspectRatio: 40 / 25,
      child: CustomPaint(
        painter: _DotsPainter(context.colors),
        size: Size.infinite,
      ),
    ),
  );
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter(this.colors);

  final AppColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / 40;
    for (var i = 0; i < 1000; i++) {
      final center = Offset((i % 40 + .5) * step, (i ~/ 40 + .5) * step);
      final belt = Belt.forDays(i + 1);
      // The first and the last belt have an edge, to be seen on any page.
      final (outside, inside) = switch (belt) {
        Belt.white => (colors.ring, AppColors.light.tile),
        Belt.black => (colors.text, colors.tile),
        _ => (belt.color, null),
      };
      canvas.drawCircle(center, step * .367, Paint()..color = outside);
      if (inside != null) {
        canvas.drawCircle(center, step * .23, Paint()..color = inside);
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.colors != colors;
}

class SecondQuoteScreen extends StatelessWidget {
  const SecondQuoteScreen({super.key});

  @override
  Widget build(BuildContext context) => PrecacheAvatars(
    const [(Pose.wink, Belt.white), (Pose.love, Belt.white)],
    child: AppPage(
      top: TopBar('', onBack: () => context.pop()),
      gap: Space.section,
      buttons: [
        PillButton('Got it', onTap: () => context.push(AppRoutes.name)),
      ],
      children: const [
        PageTitle('“Don’t miss 2 days in a row.”'),
        Spacer(),
        Center(child: CoachAvatar(Pose.shock, belt: Belt.white, width: 192)),
        Spacer(),
        Column(
          spacing: Space.small,
          children: [
            _Week(
              marks: [true, true, false, true],
              title: 'Miss one day',
              text: 'The streak goes down by one',
              avatar: CoachAvatar(Pose.mShy, belt: Belt.yellow, width: 76),
            ),
            _Week(
              marks: [true, true, false, false],
              title: 'Miss two',
              text: 'The streak starts again',
              avatar: _Tired(),
            ),
          ],
        ),
      ],
    ),
  );
}

class _Tired extends StatelessWidget {
  const _Tired();

  @override
  Widget build(BuildContext context) => CoachAvatar(
    Pose.mTired,
    belt: Belt.yellow,
    width: 108,
    onDark: Theme.of(context).brightness == Brightness.dark,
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
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 136),
    padding: const EdgeInsets.fromLTRB(
      Space.large,
      Space.large,
      Space.large,
      Space.medium,
    ),
    decoration: BoxDecoration(
      color: context.colors.tile,
      borderRadius: Corners.card,
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: Space.small,
                runSpacing: Space.small,
                children: [
                  for (final done in marks)
                    if (done)
                      const TickMark(done: true)
                    else
                      DashedCircle(
                        size: Sizes.tick,
                        color: context.colors.ring,
                        width: 2,
                      ),
                ],
              ),
              const SizedBox(height: Space.large),
              NameAndDetail(title, text),
              const SizedBox(height: Space.tiny),
            ],
          ),
        ),
        avatar,
      ],
    ),
  );
}
