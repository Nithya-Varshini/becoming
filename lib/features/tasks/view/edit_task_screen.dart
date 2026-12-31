import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/link_card.dart';
import '../../../core/widgets/moment_page.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../core/widgets/sheet.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../bloc/tasks_bloc.dart';
import 'pause_sheet.dart';

class EditTaskScreen extends StatelessWidget {
  const EditTaskScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context) {
    final task = context.read<TasksBloc>().state.task(taskId);
    return task == null
        ? AppPage(
            top: TopBar(
              '',
              close: true,
              onBack: () => context.go(AppRoutes.me),
            ),
            children: const [],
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
        b: TextEditingController(text: _task.goals[b.day] ?? ''),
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
      for (final MapEntry(key: belt, value: text) in _goals.entries)
        if (text.text.trim().isNotEmpty) belt.day: text.text.trim(),
    },
  );

  void _save() {
    context.read<TasksBloc>().add(TaskEdited(_edited));
    context.pop();
    showNote(context, 'Saved');
  }

  Future<void> _pause() async {
    final bloc = context.read<TasksBloc>();
    final today = bloc.state.today;
    final until = await showPauseSheet(
      context,
      name: _name.text.trim(),
      today: today,
    );
    if (until == null || !mounted) return;
    bloc.add(TaskEdited(_edited.pausedUntil(until, today: today)));
    context.go(AppRoutes.me);
  }

  void _startAgain() {
    final bloc = context.read<TasksBloc>();
    bloc.add(TaskEdited(_edited.startedAgain(bloc.state.today)));
    context.go(AppRoutes.me);
  }

  Future<void> _delete() async {
    final bloc = context.read<TasksBloc>();
    final belt = Belt.forDays(bloc.state.doneDays(_task.id));
    final sure = await showAppSheet<bool>(
      context,
      handle: false,
      builder: (sheet) => [
        Center(child: CoachAvatar(Pose.sad, belt: belt, width: 152)),
        CenteredTitle(
          'Delete ${_task.name}?',
          'Its clips and belts go too. Pausing keeps them.',
        ),
        SheetButtons([
          PillButton('Keep it', onTap: () => Navigator.of(sheet).pop(false)),
          PillButton.text('Delete', onTap: () => Navigator.of(sheet).pop(true)),
        ]),
      ],
    );
    if (sure != true || !mounted) return;
    // Leave first, so that no page looks for the deleted task.
    context.go(AppRoutes.me);
    bloc.add(TaskDeleted(_task.id));
  }

  @override
  Widget build(BuildContext context) {
    final tasks = context.read<TasksBloc>().state;
    final profile = context.watch<ProfileBloc>().state.profile;
    final ready = _name.text.trim().isNotEmpty;
    final paused = tasks.isPaused(_task);

    return AppPage(
      top: TopBar('Edit task', close: true, onBack: () => context.pop()),
      buttons: [PillButton('Save', onTap: ready ? _save : null)],
      children: [
        _Avatars(
          selected: _icon,
          onPicked: (icon) => setState(() => _icon = icon),
        ),
        AppField(
          controller: _name,
          label: 'Name',
          hint: 'Name of the task',
          maxLength: 28,
          action: TextInputAction.next,
          onChanged: (_) => setState(() {}),
        ),
        AppField(
          controller: _becoming,
          label: 'I’m becoming',
          hint: 'someone who keeps going',
          maxLength: 60,
          action: TextInputAction.next,
        ),
        AppField(
          controller: _endGoal,
          label: 'End goal',
          hint: 'What do you want to reach?',
          maxLength: 60,
          action: TextInputAction.next,
        ),
        AppField(
          controller: _cue,
          label: 'I’ll do it',
          hint: 'after my morning tea',
          maxLength: 40,
        ),
        LinkCard(
          children: [
            LinkRow(
              'Reminders',
              detail: profile.reminderTimes,
              onTap: () => context.push(AppRoutes.reminders),
            ),
          ],
        ),
        ButtonPair(
          PillButton.light(
            paused ? 'Start again now' : 'Pause task',
            height: Sizes.smallButton,
            onTap: !ready
                ? null
                : paused
                ? _startAgain
                : _pause,
          ),
          PillButton.text('Delete', onTap: _delete),
        ),
        if (_goals.isNotEmpty)
          Section(
            'Goals along the way',
            children: [
              GoalFields(
                rows: [
                  for (final MapEntry(key: belt, value: text) in _goals.entries)
                    (
                      belt.color,
                      'Day ${withComma(belt.day)}',
                      'Your goal',
                      text,
                    ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}

/// The avatars side by side. They scroll to both edges of the screen.
class _Avatars extends StatefulWidget {
  const _Avatars({required this.selected, required this.onPicked});

  final String selected;
  final ValueChanged<String> onPicked;

  static const double _size = 64;

  @override
  State<_Avatars> createState() => _AvatarsState();
}

class _AvatarsState extends State<_Avatars> {
  // Starts with the chosen avatar in view.
  late final _scroll = ScrollController(
    initialScrollOffset:
        (taskIcons.indexOf(widget.selected) - 2).clamp(0, 3) *
        (_Avatars._size + Space.small),
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _Avatars._size,
    child: OverflowBox(
      maxWidth: MediaQuery.sizeOf(context).width,
      child: ListView.separated(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Space.large),
        itemCount: taskIcons.length,
        separatorBuilder: (_, _) => const SizedBox(width: Space.small),
        itemBuilder: (context, i) {
          final icon = taskIcons[i];
          final on = icon == widget.selected;
          return Pressable(
            onTap: () => widget.onPicked(icon),
            label: 'Picture: $icon',
            selected: on,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: _Avatars._size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: on ? Belt.yellow.color : context.colors.dock,
              ),
              child: SmallAvatar(icon, belt: Belt.white, size: 52),
            ),
          );
        },
      ),
    ),
  );
}
