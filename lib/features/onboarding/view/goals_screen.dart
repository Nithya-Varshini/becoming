import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../../tasks/bloc/tasks_bloc.dart';
import 'step_dots.dart';

/// Motto, end goal and goals along the way. All of it can be skipped.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key, required this.task});

  final Task task;

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  static const _hints = {
    7: 'A small first win',
    30: 'What is easier now?',
    100: 'Do it without thinking',
    365: 'A year from now',
    1000: 'Who will you be?',
  };

  final _becoming = TextEditingController();
  final _endGoal = TextEditingController();
  final _cue = TextEditingController();
  late final _goals = {
    // The next three belts that fit on the chosen path.
    for (final b in Belt.values.skip(1).where((b) => b.day <= widget.task.pathDays).take(3))
      b: TextEditingController(),
  };

  @override
  void dispose() {
    _becoming.dispose();
    _endGoal.dispose();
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
            endGoal: _endGoal.text.trim(),
            cue: _cue.text.trim(),
            goals: {
              for (final MapEntry(key: belt, value: text) in _goals.entries)
                if (text.text.trim().isNotEmpty) belt.day: text.text.trim(),
            },
          )
        : widget.task;
    context.read<TasksBloc>().add(TaskAdded(task));
    final onboarded = context.read<ProfileBloc>().state.profile.onboarded;
    context.go(onboarded ? AppRoutes.home : AppRoutes.reminders);
  }

  @override
  Widget build(BuildContext context) {
    final onboarded = context.read<ProfileBloc>().state.profile.onboarded;
    return Theme(
      data: appTheme(dark: true),
      child: Screen(
        color: AppColors.dark.ground,
        textColor: Palette.milk,
        children: [
          TopBar(
            widget.task.name,
            onBack: () => context.pop(),
            buttonColor: Palette.chip,
            iconColor: Palette.milk,
            trailing: [
              Pressable(
                onTap: () => _finish(withGoals: false),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Skip',
                    style: body(17, color: Palette.muted, weight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
          const BigTitle('Why does it matter to you?', size: 38),
          Panel(
            color: Palette.chip,
            child: Column(
              children: [
                LineField(
                  controller: _becoming,
                  label: 'I’m becoming',
                  hint: 'someone who keeps going',
                  maxLength: 60,
                ),
                const SizedBox(height: 16),
                LineField(
                  controller: _endGoal,
                  label: 'End goal',
                  hint: 'What do you want to reach?',
                  maxLength: 60,
                ),
                const SizedBox(height: 16),
                LineField(
                  controller: _cue,
                  label: 'I’ll do it',
                  hint: 'after my morning tea',
                  maxLength: 40,
                  action: TextInputAction.done,
                ),
              ],
            ),
          ),
          if (_goals.isNotEmpty)
            Panel(
              color: Palette.chip,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Goals along the way', style: heading(20)),
                  for (final MapEntry(key: belt, value: text) in _goals.entries)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: belt.color,
                              border: Border.all(
                                color: belt.isDark ? Palette.milk : belt.color,
                                width: 1.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 78,
                            child: Text(
                              'Day ${withComma(belt.day)}',
                              style: body(16, weight: FontWeight.w600),
                            ),
                          ),
                          Expanded(
                            child: LineField(
                              controller: text,
                              hint: _hints[belt.day] ?? '',
                              size: 17,
                              maxLength: 50,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          const Spacer(),
          if (!onboarded) const StepDots(4),
          PillButton(
            onboarded ? 'Add task' : 'Next',
            color: Palette.milk,
            textColor: Palette.ink,
            onTap: () => _finish(withGoals: true),
          ),
        ],
      ),
    );
  }
}
