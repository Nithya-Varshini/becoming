import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/services/widget_service.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/coach_says.dart';
import '../../../core/widgets/flame.dart';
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
      height: 220,
      child: TodayScene(
        night: false,
        child: Padding(
          padding: EdgeInsets.all(Space.large),
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: WidgetPicture(
                WidgetMood.nice,
                word: 'Nice! 4 to go',
                count: '22',
                belt: Belt.teal,
                flame: FlameLook.yellow,
              ),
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
    (WidgetMood.power, 'Power up!', '21', FlameLook.grey),
    (WidgetMood.oneLeft, 'Just 1 to go!', '22', FlameLook.yellow),
    (WidgetMood.rest, 'Rest well!', '22', FlameLook.yellow),
  ];

  @override
  Widget build(BuildContext context) => Row(
    spacing: Space.medium,
    children: [
      for (final (mood, word, count, flame) in _shown)
        Expanded(
          child: AspectRatio(
            aspectRatio: 1,
            child: WidgetPicture(
              mood,
              word: word,
              count: count,
              belt: Belt.yellow,
              flame: flame,
            ),
          ),
        ),
    ],
  );
}
