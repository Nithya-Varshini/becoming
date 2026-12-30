import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../../tasks/bloc/tasks_bloc.dart';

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
    if (onboarded) showNote(context, 'Added. Today is day 1');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final line = c.sub.withValues(alpha: .35);
    return PrecacheAvatars(
      const [
        (Pose.thumbs, Belt.white),
        (Pose.mHello, Belt.yellow),
        (Pose.eat, Belt.white),
        (Pose.mTired, Belt.yellow),
      ],
      child: Screen(
        children: [
          TopBar(
            widget.task.name,
            onBack: () => context.pop(),
            trailing: [
              Pressable(
                onTap: () => _finish(withGoals: false),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'Skip',
                    style: body(17, color: c.sub, weight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Why does\nit matter\nto you?',
                        style: heading(36).copyWith(letterSpacing: 36 * -.04),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const CoachAvatar(Pose.study, belt: Belt.white, width: 118),
              ],
            ),
          ),
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              children: [
                LineField(
                  controller: _becoming,
                  label: 'I’m becoming',
                  hint: 'someone who looks after their body',
                  maxLength: 60,
                  pad: 10,
                  lineColor: line,
                ),
                const SizedBox(height: 13),
                LineField(
                  controller: _endGoal,
                  label: 'End goal',
                  hint: 'What do you want to reach?',
                  maxLength: 60,
                  pad: 10,
                  lineColor: line,
                ),
                const SizedBox(height: 13),
                LineField(
                  controller: _cue,
                  label: 'I’ll do it',
                  hint: 'after my morning tea',
                  maxLength: 40,
                  pad: 10,
                  lineColor: line,
                  action: TextInputAction.done,
                ),
              ],
            ),
          ),
          if (_goals.isNotEmpty)
            Panel(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Goals along the way', style: heading(20)),
                  for (final MapEntry(key: belt, value: text) in _goals.entries)
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 54),
                      child: Row(
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: belt.color,
                              border: Border.all(
                                color: belt.isDark ? c.sub : belt.color,
                                width: 1.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 13),
                          SizedBox(
                            width: 83,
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
                              lineColor: line,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          const Spacer(),
          PillButton(
            'Next',
            color: c.on,
            textColor: c.onText,
            onTap: () => _finish(withGoals: true),
          ),
        ],
      ),
    );
  }
}
