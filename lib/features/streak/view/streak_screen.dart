import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/services/streak_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';

class StreakScreen extends StatelessWidget {
  const StreakScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tasks = context.watch<TasksBloc>().state;
    final streak = tasks.streak;
    final look = FlameLook.of(streak);
    final done = {for (final e in tasks.entries) e.day};
    final toGo = Streak.blueFrom - streak.count;
    void leave() =>
        context.canPop() ? context.pop() : context.go(AppRoutes.home);

    return Screen(
      children: [
        TopBar(
          'Streak',
          onBack: leave,
          trailing: [
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Text('Best ${streak.best}', style: body(16, color: c.sub)),
            ),
          ],
        ),
        Panel(
          radius: 38,
          padding: const EdgeInsets.fromLTRB(22, 22, 16, 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LivingFlame(look, size: 118),
                    const SizedBox(height: 6),
                    FittedBox(
                      child: Text(
                        '${streak.count}',
                        style: heading(
                          100,
                          color: streak.litToday ? _numberColor(context) : c.sub,
                        ).copyWith(height: 1),
                      ),
                    ),
                    Text(
                      'days in a row',
                      style: body(18, weight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              Coach(
                streak.litToday ? Mood.happy : Mood.ready,
                belt: tasks.topBelt,
                width: 180,
              ),
            ],
          ),
        ),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
          child: Row(
            children: [
              for (var i = 6; i >= 0; i--)
                Expanded(
                  child: _Day(
                    day: addDays(tasks.today, -i),
                    done: done.contains(addDays(tasks.today, -i)),
                    isToday: i == 0,
                  ),
                ),
            ],
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('How your flame changes', style: heading(20)),
              const _Look(FlameLook.grey, 'Grey', 'Nothing done yet today'),
              const _Look(
                FlameLook.yellow,
                'Yellow',
                'You did a task, so the streak went up',
              ),
              _Look(
                FlameLook.blue,
                'Yellow with blue',
                toGo > 0
                    ? '${Streak.blueFrom} days and more, $toGo to go'
                    : '${Streak.blueFrom} days and more',
              ),
            ],
          ),
        ),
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

  /// Yellow text is hard to read on white, so light mode uses dark text.
  Color _numberColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? Belt.yellow.color
      : context.colors.text;
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.done, required this.isToday});

  final DateTime day;
  final bool done;
  final bool isToday;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${weekdayShort(day)}, ${done ? 'done' : 'not done'}',
    excludeSemantics: true,
    child: Column(
      children: [
        Flame(done ? FlameLook.yellow : FlameLook.grey, size: 38),
        const SizedBox(height: 7),
        Text(
          weekdayShort(day),
          style: body(
            15,
            color: isToday ? context.colors.text : context.colors.sub,
            weight: isToday ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    ),
  );
}

class _Look extends StatelessWidget {
  const _Look(this.look, this.title, this.text);

  final FlameLook look;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Row(
      children: [
        Flame(look, size: 40),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: body(18, weight: FontWeight.w600)),
              Text(text, style: body(16, color: context.colors.sub)),
            ],
          ),
        ),
      ],
    ),
  );
}
