import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';

class MissedScreen extends StatelessWidget {
  const MissedScreen({super.key});

  /// Lets the user add a task they did yesterday but forgot to tick.
  Future<void> _addYesterday(BuildContext context, TasksState tasks) async {
    final bloc = context.read<TasksBloc>();
    final choices = [
      for (final t in tasks.active)
        if (!t.startDay.isAfter(tasks.yesterday)) t,
    ];
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Palette.milk,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(38)),
      ),
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'What did you do yesterday?',
                style: heading(28, color: Palette.ink),
              ),
              const SizedBox(height: 16),
              for (final t in choices)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: PillButton(
                    t.name,
                    color: Palette.sand,
                    textColor: Palette.ink,
                    onTap: () => Navigator.of(sheet).pop(t.id),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null) return;
    bloc.add(TaskCompleted(picked, day: tasks.yesterday, celebrate: false));
    if (context.mounted) context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tasks = context.watch<TasksBloc>().state;
    final done = {for (final e in tasks.entries) e.day};
    final count = tasks.streak.count;
    final missedDay = weekdayShort(tasks.yesterday);

    return Screen(
      children: [
        SizedBox(
          height: 50,
          child: Row(
            children: [
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'You missed $missedDay',
                  style: body(17, weight: FontWeight.w600),
                ),
              ),
              StreakChip(
                tasks.streak,
                onTap: () => context.push(AppRoutes.streak),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
        Panel(
          color: Belt.orange.color,
          textColor: Palette.ink,
          radius: 38,
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('One miss is okay', style: heading(40)),
              const SizedBox(height: 10),
              Text(
                count > 0
                    ? 'It took one day off your streak, so it’s $count now. Do any one task today to keep it.'
                    : 'Do any one task today to light your flame.',
                style: body(18),
              ),
              const SizedBox(height: 22),
              Center(child: Coach(Mood.calm, belt: tasks.topBelt, width: 210)),
            ],
          ),
        ),
        Panel(
          child: Row(
            children: [
              for (var i = 4; i >= 0; i--)
                Expanded(
                  child: _Mark(
                    label: i == 0
                        ? 'Today'
                        : weekdayShort(addDays(tasks.today, -i)),
                    done: done.contains(addDays(tasks.today, -i)),
                    isToday: i == 0,
                  ),
                ),
            ],
          ),
        ),
        const Spacer(),
        PillButton(
          'Pick a task',
          color: c.on,
          textColor: c.onText,
          onTap: () => context.go(AppRoutes.home),
        ),
        PillButton(
          'I did one on $missedDay',
          height: 56,
          color: c.dock,
          textColor: c.text,
          onTap: () => _addYesterday(context, tasks),
        ),
      ],
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark({required this.label, required this.done, required this.isToday});

  final String label;
  final bool done;
  final bool isToday;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 50,
        height: 50,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? Belt.orange.color : null,
          border: done
              ? null
              : Border.all(
                  color: isToday ? context.colors.text : context.colors.line,
                  width: isToday ? 3 : 2,
                ),
        ),
        child: done
            ? const AppIcon(
                AppIcons.check,
                size: 26,
                width: 2.6,
                color: Palette.ink,
              )
            : null,
      ),
      const SizedBox(height: 7),
      Text(label, style: body(15, color: context.colors.sub)),
    ],
  );
}

class StartAgainScreen extends StatelessWidget {
  const StartAgainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    return Screen(
      color: Palette.milk,
      textColor: Palette.ink,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: StreakChip(
            tasks.streak,
            white: true,
            onTap: () => context.push(AppRoutes.streak),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            '${tasks.streak.missedInARow == 2 ? 'Two' : 'Some'} days went by. Let’s start again.',
            style: heading(42),
          ),
        ),
        const Spacer(),
        const Center(child: CoachPicture.tired(width: 270)),
        const Spacer(),
        Panel(
          color: Palette.ink,
          textColor: Palette.milk,
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Only the streak starts over', style: heading(23)),
              const _Kept('You keep all your belts'),
              const _Kept('You keep all your clips'),
              const _Kept('Every task stays on its day'),
            ],
          ),
        ),
        PillButton(
          'Light it again',
          color: Palette.ink,
          textColor: Palette.milk,
          onTap: () => context.go(AppRoutes.home),
        ),
      ],
    );
  }
}

class _Kept extends StatelessWidget {
  const _Kept(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      children: [
        AppIcon(AppIcons.check, width: 2.6, color: Belt.yellow.color),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: body(17))),
      ],
    ),
  );
}
