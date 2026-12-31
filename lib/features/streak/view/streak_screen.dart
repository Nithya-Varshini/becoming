import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/services/streak_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/link_card.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../core/widgets/task_row.dart';
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';
import 'week_flames.dart';

class StreakScreen extends StatelessWidget {
  const StreakScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final toGo = Streak.blueFrom - tasks.streak.count;
    return AppPage(
      top: TopBar(
        'Streak',
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoutes.home),
      ),
      gap: Space.section,
      buttons: [
        PillButton('Back to today', onTap: () => context.go(AppRoutes.home)),
      ],
      children: [
        _Count(tasks),
        Section(
          'This week',
          gap: Space.medium,
          children: [Panel(child: WeekFlames(tasks))],
        ),
        Section(
          'How your flame changes',
          gap: Space.medium,
          children: [
            Panel(
              child: Column(
                spacing: Space.medium,
                children: [
                  const _Look(FlameLook.grey, 'Grey', 'Nothing done yet today'),
                  const _Look(
                    FlameLook.yellow,
                    'Yellow',
                    'You did a task, so it went up',
                  ),
                  _Look(
                    FlameLook.blue,
                    'Yellow with blue',
                    toGo > 0
                        ? '${Streak.blueFrom} days and more, $toGo to go'
                        : 'Yours has blue in it now',
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The number, next to the coach.
class _Count extends StatelessWidget {
  const _Count(this.tasks);

  final TasksState tasks;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final streak = tasks.streak;
    final lit = streak.litToday;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      constraints: const BoxConstraints(minHeight: 208),
      padding: const EdgeInsets.fromLTRB(
        Space.bigCard,
        Space.section,
        Space.medium,
        Space.medium,
      ),
      decoration: BoxDecoration(color: c.tile, borderRadius: Corners.card),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LivingFlame(FlameLook.of(streak), size: 64),
                const SizedBox(height: Space.medium),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${streak.count}',
                    style: AppText.big.copyWith(
                      // Yellow is hard to read on white.
                      color: !lit
                          ? c.sub
                          : dark
                          ? Belt.yellow.color
                          : c.text,
                    ),
                  ),
                ),
                Text(
                  streak.count == 1 ? 'day in a row' : 'days in a row',
                  style: AppText.body.copyWith(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: Space.medium),
              ],
            ),
          ),
          CoachAvatar(
            lit ? Pose.thumbs : Pose.think,
            belt: tasks.topBelt,
            width: lit ? 192 : 172,
          ),
        ],
      ),
    );
  }
}

class _Look extends StatelessWidget {
  const _Look(this.look, this.title, this.text);

  final FlameLook look;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: Sizes.touch),
    child: Row(
      spacing: Space.large,
      children: [
        Flame(look, size: 32),
        Expanded(child: NameAndDetail(title, text)),
      ],
    ),
  );
}
