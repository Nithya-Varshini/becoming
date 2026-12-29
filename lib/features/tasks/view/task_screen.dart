import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/belt_bar.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/entry.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../recaps/view/recap_card.dart';
import '../bloc/tasks_bloc.dart';
import 'day_grid.dart';
import 'month_view.dart';

/// Inside a task: progress, past days and its recap.
class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key, required this.taskId});

  final String taskId;

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  int _tab = 0;

  void _leave() => context.canPop() ? context.pop() : context.go(AppRoutes.home);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tasks = context.watch<TasksBloc>().state;
    final task = tasks.task(widget.taskId);
    if (task == null) return Screen(children: [TopBar('', onBack: _leave)]);
    final entries = tasks.entriesOf(task.id);
    final done = tasks.isDone(task.id);

    return Screen(
      children: [
        TopBar(
          task.name,
          onBack: _leave,
          trailing: [
            StreakChip(
              tasks.streak,
              large: false,
              onTap: () => context.push(AppRoutes.streak),
            ),
            RoundButton(
              AppIcons.menu,
              label: 'Edit task',
              color: c.tile,
              iconColor: c.text,
              onTap: () => context.push(AppRoutes.editTask(task.id)),
            ),
          ],
        ),
        Segments(
          labels: const ['Progress', 'Past', 'Recap'],
          selected: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        ...switch (_tab) {
          0 => _progress(context, tasks, task, entries),
          1 => [MonthView(task: task, entries: entries, today: tasks.today)],
          _ => [RecapCard(task: task, entries: entries)],
        },
        const Spacer(),
        if (_tab == 0 && !task.paused)
          Row(
            children: [
              Expanded(
                child: PillButton(
                  done ? 'Film today again' : 'Film it',
                  icon: AppIcons.camera,
                  color: c.on,
                  textColor: c.onText,
                  onTap: () => context.push(AppRoutes.record(task.id)),
                ),
              ),
              if (!done) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: PillButton(
                    'Done',
                    icon: AppIcons.check,
                    color: c.soft,
                    textColor: c.text,
                    onTap: () =>
                        context.read<TasksBloc>().add(TaskCompleted(task.id)),
                  ),
                ),
              ],
            ],
          ),
      ],
    );
  }

  List<Widget> _progress(
    BuildContext context,
    TasksState tasks,
    Task task,
    List<Entry> entries,
  ) {
    final days = entries.length;
    final belt = Belt.forDays(days);
    final next = belt.next;
    return [
      Panel(
        color: belt.color,
        textColor: belt.isDark ? Palette.milk : Palette.ink,
        radius: 38,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
        onTap: () => context.push(AppRoutes.beltsOf(task.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${belt.label} belt', style: body(15, weight: FontWeight.w500)),
                if (next != null)
                  Text(
                    '${withComma(next.day - days)} days to ${next.label.toLowerCase()}',
                    style: body(15, weight: FontWeight.w500),
                  ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${tasks.dayNumber(task.id)}',
                        style: heading(96).copyWith(height: 1),
                      ),
                    ),
                  ),
                ),
                Coach(Mood.ready, belt: belt, width: 150),
              ],
            ),
            BeltStages(days: days),
          ],
        ),
      ),
      Panel(
        padding: const EdgeInsets.fromLTRB(19, 18, 19, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _Stat('$days', days == 1 ? 'day done' : 'days done'),
                _Stat(
                  '${entries.where((e) => e.isFilmed).length}',
                  'clips',
                ),
                _Stat('${_bestRun(entries)}', 'best run'),
              ],
            ),
            const SizedBox(height: 14),
            DayGrid(task: task, entries: entries, today: tasks.today),
            const SizedBox(height: 12),
            const DayGridLegend(),
          ],
        ),
      ),
      if (task.becoming.isNotEmpty || task.endGoal.isNotEmpty)
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (task.becoming.isNotEmpty)
                Text('I’m becoming ${task.becoming}.', style: heading(21)),
              if (task.endGoal.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: task.becoming.isEmpty ? 0 : 6),
                  child: Text(
                    'End goal: ${task.endGoal}',
                    style: body(16, color: context.colors.sub),
                  ),
                ),
            ],
          ),
        ),
    ];
  }

  /// The most days of this task without a gap.
  int _bestRun(List<Entry> entries) {
    var best = 0, run = 0;
    DateTime? last;
    for (final e in entries) {
      run = last != null && daysBetween(last, e.day) == 1 ? run + 1 : 1;
      if (run > best) best = run;
      last = e.day;
    }
    return best;
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.number, this.label);

  final String number;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(number, style: heading(30)),
        Text(label, style: body(15, color: context.colors.sub)),
      ],
    ),
  );
}
