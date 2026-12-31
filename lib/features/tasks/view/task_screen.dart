import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/belt_bar.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/link_card.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../recaps/services/recap_service.dart';
import '../bloc/tasks_bloc.dart';
import 'day_grid.dart';

/// Inside a task: the belt, the last weeks, past days and the recap.
class TaskScreen extends StatelessWidget {
  const TaskScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final task = tasks.task(taskId);
    void leave() => context.canPop() ? context.pop() : context.go(AppRoutes.me);
    if (task == null) {
      return AppPage(
        top: TopBar('', onBack: leave),
        children: const [],
      );
    }
    final entries = tasks.entriesOf(task.id);
    final clips = entries.where((e) => e.isFilmed).length;
    final next = Belt.forDays(entries.length).next;
    final recap = const RecapService().newest(task, tasks.entries);
    final open = !tasks.isDone(task.id) && !tasks.isPaused(task);

    return AppPage(
      top: TopBar(
        task.name,
        onBack: leave,
        trailing: [
          RoundButton(
            AppIcons.pencil,
            label: 'Edit task',
            onTap: () => context.push(AppRoutes.editTask(task.id)),
          ),
        ],
      ),
      buttons: [
        if (open)
          ButtonPair(
            PillButton.light(
              'Done',
              icon: AppIcons.check,
              onTap: () =>
                  context.read<TasksBloc>().add(TaskCompleted(task.id)),
            ),
            PillButton(
              'Film it',
              icon: AppIcons.camera,
              onTap: () => context.push(AppRoutes.record(task.id)),
            ),
          ),
      ],
      children: [
        _BeltCard(tasks: tasks, task: task),
        Panel(
          child: Row(
            children: [
              _Number(
                entries.length,
                entries.length == 1 ? 'day done' : 'days done',
              ),
              _Number(clips, clips == 1 ? 'clip' : 'clips'),
              if (next != null)
                _Number(next.day - entries.length, 'to next belt'),
            ],
          ),
        ),
        Section(
          'Last 19 weeks',
          children: [
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Space.medium,
                children: [
                  DayGrid(task: task, entries: entries, today: tasks.today),
                  const DayGridLegend(),
                ],
              ),
            ),
          ],
        ),
        LinkCard(
          children: [
            LinkRow(
              'Past days',
              onTap: () => context.push(AppRoutes.pastDays(task.id)),
            ),
            if (recap != null)
              LinkRow(
                'Recap',
                onTap: () => context.push(AppRoutes.recap(task.id, recap.part)),
              ),
          ],
        ),
      ],
    );
  }
}

/// The day number on the colour of the belt, and the way to the next one.
class _BeltCard extends StatelessWidget {
  const _BeltCard({required this.tasks, required this.task});

  final TasksState tasks;
  final Task task;

  static const _room = Size(164, 136);

  @override
  Widget build(BuildContext context) {
    final days = tasks.doneDays(task.id);
    final belt = Belt.forDays(days);
    final pose = Pose.values.byName(task.icon);
    final back = dayOrBack(tasks, task);
    final extra = tasks.isPaused(task)
        ? ', ${back[0].toLowerCase()}${back.substring(1)}'
        : tasks.isDone(task.id)
        ? ', done today'
        : '';
    return Panel(
      color: belt.color,
      textColor: belt.isDark ? Palette.milk : Palette.ink,
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          Positioned(
            right: Space.large,
            bottom: 56,
            child: CoachAvatar(
              pose,
              belt: belt,
              width: CoachAvatar.fit(pose, _room),
            ),
          ),
          Container(
            constraints: const BoxConstraints(minHeight: 200),
            padding: const EdgeInsets.fromLTRB(
              Space.bigCard,
              Space.bigCard,
              Space.bigCard,
              Space.huge,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Day',
                  style: AppText.body.copyWith(fontWeight: FontWeight.w500),
                ),
                Text(
                  withComma(tasks.dayNumber(task.id)),
                  maxLines: 1,
                  style: AppText.big,
                ),
                const SizedBox(height: Space.tiny),
                // Beside the coach.
                FractionallySizedBox(
                  widthFactor: .56,
                  child: Text(
                    '${belt.label} belt$extra',
                    style: AppText.detail.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: Space.bigCard,
            right: Space.bigCard,
            bottom: Space.medium,
            child: BeltBar(days: days),
          ),
        ],
      ),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number(this.number, this.label);

  final int number;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(withComma(number), style: AppText.section),
        Text(
          label,
          textAlign: TextAlign.center,
          style: AppText.label.copyWith(
            color: context.colors.sub,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    ),
  );
}
