import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../onboarding/view/new_task_screen.dart' show IconRow;
import '../bloc/tasks_bloc.dart';

class EditTaskScreen extends StatelessWidget {
  const EditTaskScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final task = context.read<TasksBloc>().state.task(taskId);
    return task == null
        ? Screen(
            children: [TopBar('', onBack: () => context.go(AppRoutes.home))],
          )
        : _Form(task: task);
  }
}

class _Form extends StatefulWidget {
  const _Form({required this.task});

  final Task task;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  Task get _task => widget.task;

  late final _name = TextEditingController(text: _task.name);
  late final _becoming = TextEditingController(text: _task.becoming);
  late final _endGoal = TextEditingController(text: _task.endGoal);
  late final _cue = TextEditingController(text: _task.cue);
  late final _goals = {
    for (final b in Belt.values.skip(1))
      if (b.day <= _task.pathDays)
        b.day: TextEditingController(text: _task.goals[b.day] ?? ''),
  };
  late String _icon = _task.icon;

  @override
  void dispose() {
    _name.dispose();
    _becoming.dispose();
    _endGoal.dispose();
    _cue.dispose();
    for (final c in _goals.values) {
      c.dispose();
    }
    super.dispose();
  }

  Task get _edited => _task.copyWith(
    name: _name.text.trim(),
    icon: _icon,
    becoming: _becoming.text.trim(),
    endGoal: _endGoal.text.trim(),
    cue: _cue.text.trim(),
    goals: {
      for (final MapEntry(key: day, value: text) in _goals.entries)
        if (text.text.trim().isNotEmpty) day: text.text.trim(),
    },
  );

  void _save() {
    context.read<TasksBloc>().add(TaskEdited(_edited));
    context.pop();
  }

  void _pause() {
    context.read<TasksBloc>().add(
      TaskEdited(_edited.copyWith(paused: !_task.paused)),
    );
    context.go(AppRoutes.home);
  }

  Future<void> _delete() async {
    final sure = await confirm(
      context,
      title: 'Delete “${_task.name}”?',
      message: 'All its days, belts and clips will be deleted from this phone.',
      action: 'Delete task',
    );
    if (!sure || !mounted) return;
    // Leave first, so that no page looks for the deleted task.
    final bloc = context.read<TasksBloc>();
    context.go(AppRoutes.home);
    bloc.add(TaskDeleted(_task.id));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final belt = Belt.forDays(
      context.read<TasksBloc>().state.doneDays(_task.id),
    );
    final text = belt.isDark ? Palette.milk : Palette.ink;
    final ready = _name.text.trim().isNotEmpty;

    return Screen(
      children: [
        TopBar(
          'Edit task',
          close: true,
          onBack: () => context.pop(),
          trailing: [
            SizedBox(
              width: 92,
              child: PillButton(
                'Save',
                height: 50,
                color: c.on,
                textColor: c.onText,
                onTap: ready ? _save : null,
              ),
            ),
          ],
        ),
        Panel(
          color: belt.color,
          textColor: text,
          radius: 38,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LineField(
                controller: _name,
                hint: 'Name of the task',
                size: 30,
                weight: FontWeight.w600,
                color: text,
                hintColor: text.withValues(alpha: .6),
                lineColor: text,
                lineWidth: 2,
                maxLength: 28,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 18),
              IconRow(
                selected: _icon,
                color: Palette.milk.withValues(alpha: .35),
                selectedColor: Palette.milk,
                onPicked: (icon) => setState(() => _icon = icon),
              ),
            ],
          ),
        ),
        Panel(
          child: Column(
            children: [
              LineField(
                controller: _becoming,
                label: 'I’m becoming',
                hint: 'someone who keeps going',
                maxLength: 60,
              ),
              const SizedBox(height: 14),
              LineField(
                controller: _endGoal,
                label: 'End goal',
                hint: 'What do you want to reach?',
                maxLength: 60,
              ),
              const SizedBox(height: 14),
              LineField(
                controller: _cue,
                label: 'I’ll do it',
                hint: 'after my morning tea',
                maxLength: 40,
              ),
            ],
          ),
        ),
        if (_goals.isNotEmpty)
          Panel(
            child: Column(
              children: [
                for (final (i, MapEntry(key: day, value: controller))
                    in _goals.entries.indexed) ...[
                  if (i > 0) const SizedBox(height: 14),
                  LineField(
                    controller: controller,
                    label: 'Goal for day ${withComma(day)}',
                    hint: 'Optional',
                    maxLength: 50,
                  ),
                ],
              ],
            ),
          ),
        const Spacer(),
        Row(
          children: [
            Expanded(
              child: PillButton(
                _task.paused ? 'Start again' : 'Pause task',
                color: c.dock,
                textColor: c.text,
                onTap: ready ? _pause : null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: PillButton(
                'Delete task',
                color: Colors.transparent,
                textColor: c.text,
                border: c.sub,
                onTap: _delete,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
