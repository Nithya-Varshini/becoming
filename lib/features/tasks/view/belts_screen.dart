import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_dock.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../bloc/tasks_bloc.dart';

/// The six belts of one task. Opened from the bar at the bottom, it starts
/// with the task that has the most days and lets the user switch.
class BeltsScreen extends StatefulWidget {
  const BeltsScreen({super.key, this.taskId});

  final String? taskId;

  @override
  State<BeltsScreen> createState() => _BeltsScreenState();
}

class _BeltsScreenState extends State<BeltsScreen> {
  static const _counts = ['No', 'One', 'Two', 'Three', 'Four', 'Five', 'Six'];

  late String? _taskId = widget.taskId;

  Task? _task(TasksState tasks) {
    final chosen = tasks.task(_taskId);
    if (chosen != null || tasks.tasks.isEmpty) return chosen;
    return tasks.tasks.reduce(
      (a, b) => tasks.doneDays(b.id) > tasks.doneDays(a.id) ? b : a,
    );
  }

  @override
  Widget build(BuildContext context) {
    final fromDock = widget.taskId == null;
    final tasks = context.watch<TasksBloc>().state;
    final task = _task(tasks);
    final days = task == null ? 0 : tasks.doneDays(task.id);
    final earned = Belt.values.where((b) => days >= b.day).length;
    final left = Belt.values.length - earned;

    return Screen(
      bottom: fromDock ? const AppDock(DockTab.belts) : null,
      children: [
        TopBar(
          task?.name ?? 'Belts',
          onBack: fromDock ? null : () => context.pop(),
          trailing: [
            StreakChip(
              tasks.streak,
              large: fromDock,
              onTap: () => context.push(AppRoutes.streak),
            ),
          ],
        ),
        if (fromDock && tasks.tasks.length > 1 && task != null)
          _TaskPicker(
            tasks: tasks.tasks,
            selected: task.id,
            onPicked: (id) => setState(() => _taskId = id),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
          child: Text(
            left == 0
                ? 'All six belts earned'
                : earned == 0
                ? 'Six belts to earn'
                : '${_counts[earned]} ${earned == 1 ? 'belt' : 'belts'} earned, ${_counts[left].toLowerCase()} to go',
            style: heading(33),
          ),
        ),
        Rows(
          children: [
            for (final b in Belt.values) _BeltCard(belt: b, days: days),
          ],
        ),
      ],
    );
  }
}

class _TaskPicker extends StatelessWidget {
  const _TaskPicker({
    required this.tasks,
    required this.selected,
    required this.onPicked,
  });

  final List<Task> tasks;
  final String selected;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final t in tasks)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: PillButton(
                t.name,
                height: 46,
                color: t.id == selected ? c.on : c.tile,
                textColor: t.id == selected ? c.onText : c.text,
                onTap: () => onPicked(t.id),
              ),
            ),
        ],
      ),
    );
  }
}

class _BeltCard extends StatelessWidget {
  const _BeltCard({required this.belt, required this.days});

  final Belt belt;
  final int days;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final earned = days >= belt.day;
    final togo = belt.day - days;
    return SizedBox(
      height: 192,
      child: Panel(
        color: earned ? belt.color : c.tile,
        textColor: earned ? (belt.isDark ? Palette.milk : Palette.ink) : null,
        padding: EdgeInsets.zero,
        child: Stack(
          children: [
            Positioned(
              right: 10,
              bottom: 8,
              child: Opacity(
                opacity: earned ? 1 : .38,
                child: Coach(
                  earned ? Mood.happy : Mood.ready,
                  belt: belt,
                  width: 112,
                ),
              ),
            ),
            Positioned(
              left: 18,
              top: 15,
              right: 14,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(belt.label, style: heading(22)),
                        const SizedBox(height: 2),
                        Text(
                          earned
                              ? 'Day ${withComma(belt.day)}'
                              : 'In ${withComma(togo)} ${togo == 1 ? 'day' : 'days'}',
                          style: body(15),
                        ),
                      ],
                    ),
                  ),
                  if (earned)
                    const AppIcon(AppIcons.check, width: 2.8)
                  else
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: belt.color,
                        border: Border.all(color: Palette.milk, width: 2),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
