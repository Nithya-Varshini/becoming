import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_dock.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/belt_bar.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../../tasks/bloc/tasks_bloc.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final name = context.select((ProfileBloc b) => b.state.profile.name);
    final next = tasks.nextUp;
    final rest = [
      for (final t in tasks.active)
        if (t != next) t,
    ];
    // One task, and nothing done before today.
    final firstDay =
        tasks.active.length == 1 &&
        tasks.entries.every((e) => e.day == tasks.today);

    return Screen(
      bottom: const AppDock(DockTab.home),
      children: [
        SizedBox(
          height: 50,
          child: Row(
            children: [
              const SizedBox(width: 8),
              Expanded(
                child: Pressable(
                  onTap: () => context.go(AppRoutes.me),
                  child: Row(
                    children: [
                      const CoachHead(),
                      const SizedBox(width: 12),
                      Expanded(
                        child: MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.1,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: body(17, weight: FontWeight.w600),
                              ),
                              Text(
                                firstDay
                                    ? 'Your first day'
                                    : shortDate(tasks.today),
                                style: body(15, color: context.colors.sub),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              StreakChip(
                tasks.streak,
                onTap: () => context.push(AppRoutes.streak),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
        if (!firstDay)
          Segments(
            labels: const ['Today', 'Recaps'],
            selected: 0,
            onChanged: (i) {
              if (i == 1) context.go(AppRoutes.recaps);
            },
          ),
        if (tasks.active.isEmpty)
          const _NoTasks()
        else if (firstDay)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: _FirstTask(task: tasks.active.single),
          )
        else if (next == null)
          const _AllDoneCard()
        else
          _NextUp(task: next),
        if (firstDay) _FirstFlame(tasks: tasks),
        if (!firstDay && rest.isNotEmpty)
          Rows(children: [for (final t in rest) _SmallTask(task: t)]),
      ],
    );
  }
}

void _finish(BuildContext context, Task task) {
  HapticFeedback.mediumImpact();
  context.read<TasksBloc>().add(TaskCompleted(task.id));
}

/// Marks today as done, or undoes it.
Future<void> _toggle(BuildContext context, Task task) async {
  final bloc = context.read<TasksBloc>();
  final tasks = bloc.state;
  HapticFeedback.selectionClick();
  final entry = tasks.entry(task.id, tasks.today);
  if (entry == null) {
    bloc.add(TaskCompleted(task.id, celebrate: false));
    return;
  }
  if (entry.isFilmed) {
    final sure = await confirm(
      context,
      title: 'Undo today?',
      message: 'Today’s clip of “${task.name}” will be deleted.',
      action: 'Undo and delete',
    );
    if (!sure) return;
  }
  bloc.add(TaskUndone(task.id, tasks.today));
}

/// "Film it" and "Done".
class _Actions extends StatelessWidget {
  const _Actions({
    required this.task,
    required this.height,
    this.doneColor = Palette.milk,
    this.onDone,
  });

  final Task task;
  final double height;
  final Color doneColor;

  /// Instead of finishing the task.
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        flex: 5,
        child: PillButton(
          'Film it',
          icon: AppIcons.camera,
          height: height,
          color: Palette.ink,
          textColor: Palette.milk,
          onTap: () => context.push(AppRoutes.record(task.id)),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        flex: 4,
        child: PillButton(
          'Done',
          icon: AppIcons.check,
          height: height,
          color: doneColor,
          textColor: Palette.ink,
          onTap: onDone ?? () => _finish(context, task),
        ),
      ),
    ],
  );
}

String _dayText(TasksState tasks, Task task) {
  final day = tasks.dayNumber(task.id);
  return day <= task.pathDays
      ? 'Day $day of ${withComma(task.pathDays)}'
      : 'Day $day';
}

class _NextUp extends StatelessWidget {
  const _NextUp({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final days = tasks.doneDays(task.id);
    final belt = Belt.forDays(days);
    // White on dark would vanish, and black needs light text.
    final text = belt.isDark ? Palette.milk : Palette.ink;
    return Panel(
      color: belt.color,
      textColor: text,
      radius: 38,
      padding: const EdgeInsets.fromLTRB(20, 17, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Pressable(
            onTap: () => context.push(AppRoutes.task(task.id)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Next up', style: body(15, weight: FontWeight.w500)),
                      const SizedBox(height: 6),
                      Text(
                        task.name,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: heading(33),
                      ),
                      const SizedBox(height: 6),
                      Text(_dayText(tasks, task), style: body(16)),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                Coach(Mood.ready, belt: belt, width: 142),
              ],
            ),
          ),
          BeltBar(days: days, thickness: 18),
          const SizedBox(height: 8),
          _Actions(
            task: task,
            height: 52,
            doneColor: belt == Belt.white ? Palette.sand : Palette.milk,
          ),
        ],
      ),
    );
  }
}

/// The very first task gets the whole page.
class _FirstTask extends StatelessWidget {
  const _FirstTask({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final done = tasks.isDone(task.id);
    return Panel(
      color: Palette.milk,
      textColor: Palette.ink,
      radius: 38,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_dayText(tasks, task), style: body(17, weight: FontWeight.w500)),
          const SizedBox(height: 4),
          Text(
            task.name,
            style: heading(40).copyWith(letterSpacing: 40 * -.045),
          ),
          SizedBox(
            height: 269,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: CoachAvatar(
                done ? Pose.happy : Pose.excited,
                belt: Belt.white,
                width: done ? 262 : 212,
              ),
            ),
          ),
          const SizedBox(height: 6),
          BeltBar(days: tasks.doneDays(task.id), thickness: 18),
          const SizedBox(height: 10),
          _Actions(
            task: task,
            height: 56,
            doneColor: done ? Belt.yellow.color : Palette.sand,
            onDone: done ? () => _toggle(context, task) : null,
          ),
        ],
      ),
    );
  }
}

class _FirstFlame extends StatelessWidget {
  const _FirstFlame({required this.tasks});

  final TasksState tasks;

  @override
  Widget build(BuildContext context) {
    final lit = tasks.streak.litToday;
    return Panel(
      child: Row(
        children: [
          SizedBox(
            width: 37,
            height: 46,
            child: Center(
              child: LivingFlame(FlameLook.of(tasks.streak), size: 40),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lit ? 'Your streak is lit' : 'Light your streak',
                  style: heading(20),
                ),
                const SizedBox(height: 2),
                Text(
                  lit
                      ? 'Come back tomorrow for day 2'
                      : 'Any one task turns it yellow',
                  style: body(16, color: context.colors.sub),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AllDoneCard extends StatelessWidget {
  const _AllDoneCard();

  @override
  Widget build(BuildContext context) {
    final belt = context.select((TasksBloc b) => b.state.topBelt);
    return Panel(
      color: Belt.yellow.color,
      textColor: Palette.ink,
      radius: 38,
      onTap: () => context.push(AppRoutes.allDone),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('All done today', style: heading(33)),
                const SizedBox(height: 8),
                Text('See you tomorrow.', style: body(16)),
              ],
            ),
          ),
          Coach(Mood.happy, belt: belt, width: 142),
        ],
      ),
    );
  }
}

class _NoTasks extends StatelessWidget {
  const _NoTasks();

  @override
  Widget build(BuildContext context) => Panel(
    color: Palette.milk,
    textColor: Palette.ink,
    radius: 38,
    padding: const EdgeInsets.all(22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('What will you do every day?', style: heading(38)),
        const SizedBox(height: 18),
        const Center(child: Coach(Mood.thinking, belt: Belt.white, width: 220)),
        const SizedBox(height: 18),
        PillButton(
          'Add a task',
          icon: AppIcons.plus,
          color: Palette.ink,
          textColor: Palette.milk,
          onTap: () => context.push(AppRoutes.newTask),
        ),
      ],
    ),
  );
}

class _SmallTask extends StatelessWidget {
  const _SmallTask({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tasks = context.watch<TasksBloc>().state;
    final done = tasks.isDone(task.id);
    return Panel(
      radius: 32,
      padding: const EdgeInsets.fromLTRB(18, 12, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SmallAvatar(
                task.icon,
                belt: Belt.forDays(tasks.doneDays(task.id)),
                size: 44,
              ),
              TickButton(
                on: done,
                label: done ? 'Undo ${task.name}' : 'Mark ${task.name} done',
                color: c.on,
                tickColor: c.onText,
                lineColor: Palette.greyFlame,
                onTap: () => _toggle(context, task),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Pressable(
            onTap: () => context.push(AppRoutes.task(task.id)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  task.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: heading(18),
                ),
                Text(
                  'Day ${tasks.dayNumber(task.id)}',
                  style: body(15, color: c.sub),
                ),
                const SizedBox(height: 6),
                BeltBar(days: tasks.doneDays(task.id)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
