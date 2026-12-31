import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/services/widget_service.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/coach_says.dart';
import '../../../core/widgets/page_title.dart';
import '../../../core/widgets/pressable.dart';
import '../../home/view/today_scene.dart';
import '../../tasks/services/widget_plan.dart';
import 'reminders_screen.dart';
import 'widget_picture.dart';

/// The last of the first steps: the coach asks to be on the home screen. Only
/// opened when the phone lets an app add its widget.
class WidgetScreen extends StatelessWidget {
  const WidgetScreen({super.key});

  Future<void> _add(BuildContext context) async {
    await context.read<WidgetService>().pin();
    if (context.mounted) leaveFirstSteps(context);
  }

  @override
  Widget build(BuildContext context) => AppPage(
    top: StepBar(
      progress: 1,
      onBack: context.canPop() ? () => context.pop() : null,
    ),
    above: Space.large,
    gap: Space.section,
    buttons: [
      PillButton('Add widget', onTap: () => _add(context)),
      PillButton.text('Not now', onTap: () => leaveFirstSteps(context)),
    ],
    children: const [
      PageTitle('Keep your streak in sight'),
      _OnTheHills(),
      CoachSays(
        'Put me on your home screen? You’ll see your streak without opening the app, and my mood changes with your day.',
        pose: Pose.wink,
        width: 100,
      ),
      _Moods(),
    ],
  );
}

class _OnTheHills extends StatelessWidget {
  const _OnTheHills();

  @override
  Widget build(BuildContext context) => const ClipRRect(
    borderRadius: Corners.card,
    child: SizedBox(
      height: 194,
      child: TodayScene(
        night: false,
        child: Padding(
          padding: EdgeInsets.all(Space.small),
          child: FittedBox(
            child: WidgetPicture.wide(
              WidgetMood.nice,
              count: 22,
              belt: Belt.teal,
              title: '4 tasks left',
              line: 'Next: Run every day',
            ),
          ),
        ),
      ),
    ),
  );
}

class _Moods extends StatelessWidget {
  const _Moods();

  static const _shown = [
    (WidgetMood.ready, 21, Belt.yellow),
    (WidgetMood.hurry, 21, Belt.teal),
    (WidgetMood.rest, 22, Belt.orange),
  ];

  @override
  Widget build(BuildContext context) => Row(
    spacing: Space.medium,
    children: [
      for (final (mood, count, belt) in _shown)
        Expanded(
          child: AspectRatio(
            aspectRatio: 1,
            child: FittedBox(
              child: WidgetPicture.small(mood, count: count, belt: belt),
            ),
          ),
        ),
    ],
  );
}
