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
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';

class DoneScreen extends StatelessWidget {
  const DoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final completion = tasks.completion;
    final task = tasks.task(completion?.taskId);
    void leave() =>
        context.go(completion == null ? AppRoutes.home : afterDone(completion));

    if (completion == null || task == null) {
      return Screen(
        children: [
          const Spacer(),
          PillButton(
            'Back to today',
            color: context.colors.on,
            textColor: context.colors.onText,
            onTap: leave,
          ),
        ],
      );
    }

    final days = tasks.doneDays(task.id);
    final next = Belt.forDays(days).next;
    final entry = tasks.entry(task.id, completion.day);
    final streak = tasks.streak.count;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leave();
      },
      child: Screen(
        color: Belt.yellow.color,
        textColor: Palette.ink,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: StreakChip(
                tasks.streak,
                white: true,
                onTap: () => context.push(AppRoutes.streak),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'Day ${completion.dayNumber}, done.',
              style: heading(50),
            ),
          ),
          const Spacer(),
          Center(
            child: CoachSign(
              streak == 1 ? 'Day 1\nis lit' : '$streak days\nin a row',
              width: MediaQuery.sizeOf(context).width * .84,
            ),
          ),
          const Spacer(),
          Panel(
            color: Palette.ink,
            textColor: Palette.milk,
            radius: 38,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  next == null
                      ? 'You wear the black belt'
                      : '${withComma(next.day - days)} days to ${next.label.toLowerCase()}',
                  style: heading(24),
                ),
                const SizedBox(height: 10),
                BeltBar(days: days, thickness: 18),
                const SizedBox(height: 10),
                Text(
                  task.becoming.isEmpty
                      ? 'You’re becoming someone who keeps going.'
                      : 'You’re becoming ${task.becoming}.',
                  style: body(17, color: Palette.muted),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (entry != null && entry.isFilmed) ...[
                      Expanded(
                        child: PillButton(
                          'Watch it',
                          icon: AppIcons.film,
                          height: 58,
                          color: Palette.slate,
                          textColor: Palette.milk,
                          onTap: () => context.push(
                            AppRoutes.day(task.id, dayKey(entry.day)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: PillButton(
                        completion.newBelt != null ? 'One more thing' : 'Next',
                        height: 58,
                        color: Palette.milk,
                        textColor: Palette.ink,
                        onTap: leave,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
