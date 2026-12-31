import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/page_title.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/progress_line.dart';
import '../../../core/widgets/task_row.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../../tasks/bloc/tasks_bloc.dart';
import 'scene_page.dart';

/// Shown once a day, the first time the app is opened.
class WelcomeBackScreen extends StatelessWidget {
  const WelcomeBackScreen({super.key});

  void _go(BuildContext context, TasksState tasks) {
    context.read<ProfileBloc>().add(ProfileOpened(tasks.today));
    context.go(
      tasks.streak.startedOver
          ? AppRoutes.startAgain
          : tasks.streak.missedOne
          ? AppRoutes.missed
          : AppRoutes.home,
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<ProfileBloc>().state.profile.name;
    final tasks = context.watch<TasksBloc>().state;
    final next = tasks.nextUp;

    return ScenePage(
      lower: -Space.bigCard,
      behind: 56,
      coach: CoachAvatar(Pose.wave, belt: tasks.topBelt, width: 280),
      button: PillButton('Let’s go', onTap: () => _go(context, tasks)),
      children: [
        PageTitle('Welcome back, $name'),
        if (next != null) ...[
          const SizedBox(height: Space.section),
          _Next(tasks: tasks, task: next),
        ],
      ],
    );
  }
}

/// The task that is up next, and how far it is from a new belt.
class _Next extends StatelessWidget {
  const _Next({required this.tasks, required this.task});

  final TasksState tasks;
  final Task task;

  @override
  Widget build(BuildContext context) {
    final days = tasks.doneDays(task.id);
    return Container(
      padding: const EdgeInsets.all(Space.large),
      decoration: BoxDecoration(
        color: context.colors.tile,
        borderRadius: Corners.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: Space.medium,
            children: [
              TaskPicture(task.icon, belt: Belt.forDays(days)),
              Expanded(child: NameAndDetail(task.name, dayOfPath(tasks, task))),
            ],
          ),
          const SizedBox(height: Space.large),
          ProgressLine.belt(days),
          const SizedBox(height: Space.small),
          Text(
            Belt.toNext(days),
            style: AppText.detail.copyWith(color: context.colors.sub),
          ),
        ],
      ),
    );
  }
}
