import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/belt_bar.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../router/app_router.dart';
import '../bloc/tasks_bloc.dart';

/// The coach takes off the old belt and puts on the new one.
class NewBeltScreen extends StatelessWidget {
  const NewBeltScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final completion = tasks.completion;
    final task = tasks.task(completion?.taskId);
    final belt = completion?.newBelt;
    final c = context.colors;

    if (completion == null || task == null || belt == null) {
      return Screen(
        children: [
          const Spacer(),
          PillButton(
            'Back to today',
            color: c.on,
            textColor: c.onText,
            onTap: () => context.go(AppRoutes.home),
          ),
        ],
      );
    }

    final before = Belt.values[belt.index - 1];
    final next = belt.next;
    final hasClips = tasks.entriesOf(task.id).any((e) => e.isFilmed);
    final width = MediaQuery.sizeOf(context).width;
    // The next piece of news, if there is more than one today.
    void leave() => context.go(
      completion.hitSixty
          ? AppRoutes.sixty
          : completion.allDone
          ? AppRoutes.allDone
          : AppRoutes.home,
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) leave();
      },
      child: Screen(
        color: belt.color,
        textColor: belt.isDark ? Palette.milk : Palette.ink,
        gap: 0,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: StreakChip(
              tasks.streak,
              white: true,
              onTap: () => context.push(AppRoutes.streak),
            ),
          ),
          Center(
            child: CoachFilm(
              'belt_${before.name}_to_${belt.name}',
              size: width - 20,
              still: Coach(Mood.happy, belt: belt, width: 280),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${belt.label} belt', style: heading(54)),
                const SizedBox(height: 6),
                Text(
                  next == null
                      ? '1,000 days of “${task.name}”. This is who you are now.'
                      : '${withComma(belt.day)} days of “${task.name}”. ${withComma(next.day - belt.day)} more to ${next.label.toLowerCase()}.',
                  style: body(18),
                ),
              ],
            ),
          ),
          const Spacer(),
          Panel(
            color: belt == Belt.black ? Palette.slate : Palette.ink,
            textColor: Palette.milk,
            radius: 38,
            child: Column(
              children: [
                BeltBar(days: belt.day, thickness: 18),
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (hasClips) ...[
                      Expanded(
                        child: PillButton(
                          'Watch recap',
                          height: 58,
                          color: Palette.milk,
                          textColor: Palette.ink,
                          onTap: () => context.push(AppRoutes.recap(task.id)),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: PillButton(
                        'Keep going',
                        height: 58,
                        color: hasClips
                            ? const Color(0xFF45595C)
                            : Palette.milk,
                        textColor: hasClips ? Palette.milk : Palette.ink,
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
