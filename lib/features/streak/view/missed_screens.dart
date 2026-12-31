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
import '../../../core/widgets/sheet.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/dashed_circle.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/link_card.dart';
import '../../../core/widgets/moment_page.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';

class MissedScreen extends StatelessWidget {
  const MissedScreen({super.key});

  /// Lets the user add a task they did yesterday but forgot to tick.
  Future<void> _addYesterday(BuildContext context, TasksState tasks) async {
    final bloc = context.read<TasksBloc>();
    final picked = await showAppSheet<String>(
      context,
      builder: (sheet) => [
        Semantics(
          header: true,
          child: Text('What did you do yesterday?', style: AppText.title),
        ),
        SheetButtons([
          for (final t in tasks.active)
            if (!t.startDay.isAfter(tasks.yesterday))
              PillButton.light(
                t.name,
                onTap: () => Navigator.of(sheet).pop(t.id),
              ),
        ]),
      ],
    );
    if (picked == null) return;
    bloc.add(TaskCompleted(picked, day: tasks.yesterday, celebrate: false));
    if (context.mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final done = {for (final e in tasks.entries) e.day};
    final count = tasks.streak.count;

    return AppPage(
      top: _StreakBar(tasks),
      gap: Space.section,
      buttons: [
        PillButton('Pick a task', onTap: () => context.go(AppRoutes.home)),
        PillButton.text(
          'I did one on ${weekdayLong(tasks.yesterday)}',
          onTap: () => _addYesterday(context, tasks),
        ),
      ],
      children: [
        Center(child: CoachAvatar(Pose.love, belt: tasks.topBelt, width: 232)),
        CenteredTitle(
          'One miss is okay',
          count > 0
              ? 'It took one day off your streak, so it’s $count now. Do any task today to keep it.'
              : 'Do any task today to light your flame.',
        ),
        Panel(
          child: Row(
            children: [
              for (var ago = 4; ago >= 0; ago--)
                Expanded(
                  child: _Mark(
                    addDays(tasks.today, -ago),
                    done: done.contains(addDays(tasks.today, -ago)),
                    isToday: ago == 0,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Only the streak, on the right.
class _StreakBar extends StatelessWidget {
  const _StreakBar(this.tasks);

  final TasksState tasks;

  @override
  Widget build(BuildContext context) => Container(
    height: Sizes.topBar,
    alignment: Alignment.centerRight,
    padding: const EdgeInsets.symmetric(horizontal: Space.large),
    child: StreakChip(
      tasks.streak,
      onTap: () => context.push(AppRoutes.streak),
    ),
  );
}

class _Mark extends StatelessWidget {
  const _Mark(this.day, {required this.done, required this.isToday});

  static const double _size = 40;

  final DateTime day;
  final bool done;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final label = isToday ? 'Today' : weekdayShort(day);
    return Semantics(
      label: '$label, ${done ? 'done' : 'not done'}',
      excludeSemantics: true,
      child: Column(
        spacing: Space.small,
        children: [
          if (done)
            const _Check(size: _size, icon: 20)
          else if (isToday)
            Container(
              width: _size,
              height: _size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: c.text, width: 2),
              ),
            )
          else
            DashedCircle(size: _size, color: c.ring, width: 2),
          Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: AppText.label.copyWith(
              color: isToday ? c.text : c.sub,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({required this.size, required this.icon});

  final double size;
  final double icon;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: Belt.yellow.color, shape: BoxShape.circle),
    child: AppIcon(AppIcons.check, size: icon, width: 2.6, color: Palette.ink),
  );
}

class StartAgainScreen extends StatelessWidget {
  const StartAgainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    return AppPage(
      top: _StreakBar(tasks),
      gap: Space.section,
      buttons: [
        PillButton('Light it again', onTap: () => context.go(AppRoutes.home)),
      ],
      children: [
        Center(child: CoachAvatar(Pose.sad, belt: tasks.topBelt, width: 208)),
        CenteredTitle(
          'Let’s start again',
          '${tasks.streak.missedInARow == 2 ? 'Two' : 'Some'} days went by, so the streak is back to 0.',
        ),
        const Section(
          'You keep everything else',
          gap: Space.medium,
          children: [
            Panel(
              child: Column(
                spacing: Space.large,
                children: [
                  _Kept('All your belts'),
                  _Kept('All your clips'),
                  _Kept('Your day numbers'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Kept extends StatelessWidget {
  const _Kept(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Space.medium,
    children: [
      const _Check(size: Sizes.icon, icon: 16),
      Expanded(child: Text(text)),
    ],
  );
}
