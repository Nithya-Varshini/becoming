import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/moment_page.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/progress_line.dart';
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';

/// After a day is filmed, or finished from the page of the task.
class DoneScreen extends StatelessWidget {
  const DoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final completion = tasks.completion;
    final task = tasks.task(completion?.taskId);
    void leave() =>
        context.go(completion == null ? AppRoutes.home : afterDone(completion));

    if (completion == null || task == null) return NothingHere(onLeave: leave);

    final days = tasks.doneDays(task.id);
    final belt = Belt.forDays(days);
    final entry = tasks.entry(task.id, completion.day);

    return MomentPage(
      color: belt.color,
      textColor: belt.isDark ? Palette.milk : Palette.ink,
      onLeave: leave,
      trailing: StreakChip(
        tasks.streak,
        white: true,
        onTap: () => context.push(AppRoutes.streak),
      ),
      above: MomentWords(
        coach: CoachAvatar(Pose.party, belt: belt, width: 312),
        title: 'Day ${withComma(completion.dayNumber)}, done',
        text: task.name,
      ),
      buttons: [
        if (entry != null && entry.isFilmed)
          ButtonPair(
            PillButton.light(
              'Watch it',
              onTap: () =>
                  context.push(AppRoutes.day(task.id, dayKey(entry.day))),
            ),
            PillButton('Next', onTap: leave),
          )
        else
          PillButton('Next', onTap: leave),
      ],
      children: [
        Container(
          padding: const EdgeInsets.all(Space.large),
          decoration: BoxDecoration(
            color: context.colors.tile,
            borderRadius: Corners.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.medium,
            children: [
              Text(Belt.toNext(days), style: AppText.section),
              ProgressLine.belt(days),
              Text(
                task.becoming.isEmpty
                    ? 'You’re becoming someone who keeps going.'
                    : 'You’re becoming ${task.becoming}.',
                style: AppText.detail.copyWith(color: context.colors.sub),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Only seen when a page is opened without its news, so it leads back.
class NothingHere extends StatelessWidget {
  const NothingHere({super.key, required this.onLeave});

  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) => AppPage(
    buttons: [PillButton('Back to today', onTap: onLeave)],
    children: const [],
  );
}
