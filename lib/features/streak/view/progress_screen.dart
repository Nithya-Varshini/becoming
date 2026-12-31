import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/services/streak_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_dock.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/progress_line.dart';
import '../../../core/widgets/screen.dart';
import '../../../core/widgets/task_row.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';

/// The streak, and how far each task is on the way to its next belt.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    void openStreak() => context.push(AppRoutes.streak);
    return AppPage(
      top: TitleBar(
        'Progress',
        trailing: StreakChip(tasks.streak, onTap: openStreak),
      ),
      bar: const AppDock(DockTab.progress),
      gap: Space.section,
      children: [
        Pressable(onTap: openStreak, child: _Week(tasks)),
        if (tasks.tasks.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.small,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: Space.tiny),
                child: Semantics(
                  header: true,
                  child: Text('Your belts', style: AppText.section),
                ),
              ),
              for (final task in tasks.tasks) _TaskBelt(tasks, task),
            ],
          ),
      ],
    );
  }
}

/// The streak and the last seven days.
class _Week extends StatelessWidget {
  const _Week(this.tasks);

  final TasksState tasks;

  @override
  Widget build(BuildContext context) {
    final streak = tasks.streak;
    final done = {for (final e in tasks.entries) e.day};
    return Panel(
      child: Column(
        spacing: Space.large,
        children: [
          Row(
            spacing: Space.medium,
            children: [
              Flame(FlameLook.of(streak), size: 48),
              Expanded(
                child: NameAndDetail(
                  '${streak.count} ${streak.count == 1 ? 'day' : 'days'} in a row',
                  'Best ${streak.best}',
                ),
              ),
              AppIcon(AppIcons.next, color: context.colors.sub),
            ],
          ),
          Row(
            children: [
              for (var ago = 6; ago >= 0; ago--)
                Expanded(
                  child: _Day(
                    addDays(tasks.today, -ago),
                    look: !done.contains(addDays(tasks.today, -ago))
                        ? FlameLook.grey
                        : streak.count - ago >= Streak.blueFrom
                        ? FlameLook.blue
                        : FlameLook.yellow,
                    isToday: ago == 0,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day(this.day, {required this.look, required this.isToday});

  final DateTime day;
  final FlameLook look;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label:
          '${weekdayShort(day)}, ${look == FlameLook.grey ? 'not done' : 'done'}',
      excludeSemantics: true,
      child: Column(
        spacing: Space.small,
        children: [
          Flame(look, size: 28),
          Text(
            weekdayShort(day),
            maxLines: 1,
            softWrap: false,
            style: AppText.label.copyWith(
              color: isToday ? c.text : c.sub,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskBelt extends StatelessWidget {
  const _TaskBelt(this.tasks, this.task);

  final TasksState tasks;
  final Task task;

  @override
  Widget build(BuildContext context) {
    final sub = AppText.detail.copyWith(color: context.colors.sub);
    final days = tasks.doneDays(task.id);
    return Opacity(
      opacity: task.paused ? .55 : 1,
      child: Panel(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.large,
          vertical: Space.medium,
        ),
        child: Row(
          spacing: Space.medium,
          children: [
            TaskPicture(task.icon, belt: Belt.forDays(days)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Space.small,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    spacing: Space.small,
                    children: [
                      Expanded(
                        child: Text(
                          task.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.name,
                        ),
                      ),
                      Text(
                        task.paused ? 'Paused' : dayOfPath(tasks, task),
                        style: sub,
                      ),
                    ],
                  ),
                  ProgressLine.belt(days),
                  Text(Belt.toNext(days), style: sub),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
