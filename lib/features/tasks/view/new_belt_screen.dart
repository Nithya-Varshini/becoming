import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/belt_bar.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/confetti.dart';
import '../../../core/widgets/moment_page.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../router/app_router.dart';
import '../../home/view/done_screen.dart';
import '../bloc/tasks_bloc.dart';

/// The coach gets the new belt over the old one.
class NewBeltScreen extends StatelessWidget {
  const NewBeltScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final completion = tasks.completion;
    final task = tasks.task(completion?.taskId);
    final belt = completion?.newBelt;
    if (completion == null || task == null || belt == null) {
      return NothingHere(onLeave: () => context.go(AppRoutes.home));
    }

    // The next piece of news, if there is more than one today.
    void leave() => context.go(afterBelt(completion));

    return MomentPage(
      color: belt.color,
      textColor: belt.isDark ? Palette.milk : Palette.ink,
      onLeave: leave,
      behind: const Confetti(),
      above: MomentWords(
        coach: CoachAvatar(
          belt.index < Belt.teal.index ? Pose.happy : Pose.party,
          belt: belt,
          beltBefore: Belt.values[belt.index - 1],
          width: 300,
        ),
        title: '${belt.label} belt',
        text: '${task.name}, ${withComma(belt.day)} days in.',
      ),
      buttons: [PillButton('Keep going', onTap: leave)],
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.small,
            children: [
              BeltStages(days: belt.day),
              Text(
                Belt.toNext(belt.day),
                style: AppText.detail.copyWith(color: context.colors.sub),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
