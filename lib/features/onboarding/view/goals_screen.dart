import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/coach_says.dart';
import '../../../core/widgets/page_title.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../../tasks/bloc/tasks_bloc.dart';

/// The reason, the time and the goals along the way. All of it can be skipped.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key, required this.task});

  final Task task;

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  static const _hints = {
    7: 'Buy a good bottle',
    30: 'No sugary drinks',
    100: 'Without thinking about it',
  };

  final _becoming = TextEditingController();
  final _cue = TextEditingController();
  late final _goals = {
    // The next three belts that fit on the chosen path.
    for (final b
        in Belt.values
            .skip(1)
            .where((b) => b.day <= widget.task.pathDays)
            .take(3))
      b: TextEditingController(),
  };

  @override
  void dispose() {
    _becoming.dispose();
    _cue.dispose();
    for (final c in _goals.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _finish({required bool withGoals}) {
    FocusScope.of(context).unfocus();
    final task = withGoals
        ? widget.task.copyWith(
            becoming: _becoming.text.trim(),
            cue: _cue.text.trim(),
            goals: {
              for (final MapEntry(key: belt, value: text) in _goals.entries)
                if (text.text.trim().isNotEmpty) belt.day: text.text.trim(),
            },
          )
        : widget.task;
    final tasks = context.read<TasksBloc>();
    // It is there already when the user came back from the reminders.
    tasks.add(
      tasks.state.task(task.id) == null ? TaskAdded(task) : TaskEdited(task),
    );
    if (!context.read<ProfileBloc>().state.profile.onboarded) {
      context.push(AppRoutes.reminders);
      return;
    }
    context.go(AppRoutes.home);
    showNote(context, 'Added. Today is day 1');
  }

  @override
  Widget build(BuildContext context) {
    final first = !context.select((ProfileBloc b) => b.state.profile.onboarded);
    return PrecacheAvatars(
      const [
        (Pose.thumbs, Belt.white),
        (Pose.mHello, Belt.yellow),
        (Pose.eat, Belt.white),
        (Pose.mTired, Belt.yellow),
      ],
      child: AppPage(
        top: StepBar(
          progress: first ? 5 / 7 : 1,
          onBack: () => context.pop(),
          onSkip: () => _finish(withGoals: false),
        ),
        above: Space.large,
        gap: Space.section,
        buttons: [PillButton('Next', onTap: () => _finish(withGoals: true))],
        children: [
          const PageTitle('Why this task?'),
          const CoachSays(
            'All of this is optional. A reason and a set time make it easier '
            'to come back every day.',
            pose: Pose.study,
            width: 88,
          ),
          Column(
            spacing: Space.large,
            children: [
              AppField(
                controller: _becoming,
                label: 'I’m becoming',
                optional: true,
                hint: 'someone who looks after their body',
                maxLength: 60,
                action: TextInputAction.next,
              ),
              AppField(
                controller: _cue,
                label: 'I’ll do it',
                optional: true,
                hint: 'after my morning tea',
                maxLength: 40,
              ),
            ],
          ),
          if (_goals.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.medium,
              children: [
                LabelAndOptional('Goals along the way', style: AppText.section),
                GoalFields(
                  rows: [
                    for (final MapEntry(key: belt, value: text)
                        in _goals.entries)
                      (
                        belt.color,
                        'Day ${withComma(belt.day)}',
                        _hints[belt.day] ?? '',
                        text,
                      ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}
