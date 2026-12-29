import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/belt_bar.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../../tasks/bloc/tasks_bloc.dart';
import 'step_dots.dart';

/// Shown once a day, the first time the app is opened.
class WelcomeBackScreen extends StatelessWidget {
  const WelcomeBackScreen({super.key});

  void _go(BuildContext context, TasksState tasks) {
    context.read<ProfileBloc>().add(ProfileOpened(tasks.today));
    context.go(
      tasks.streak.startedOver
          ? AppRoutes.startAgain
          : tasks.streak.missedOne
          ? AppRoutes.missed
          : AppRoutes.home,
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<ProfileBloc>().state.profile.name;
    final tasks = context.watch<TasksBloc>().state;
    final next = tasks.nextUp;
    final belt = tasks.topBelt;
    final days = next == null ? 0 : tasks.doneDays(next.id);
    final nextBelt = Belt.forDays(days).next;
    final width = MediaQuery.sizeOf(context).width - 20;

    return Screen(
      color: belt == Belt.white ? Belt.yellow.color : belt.color,
      textColor: belt.isDark ? Palette.milk : Palette.ink,
      children: [
        BigTitle('Welcome back, $name'),
        const Spacer(),
        Center(
          child: CoachFilm(
            'login_cheer_${belt.name}',
            size: width,
            still: Coach(Mood.happy, belt: belt, width: 250),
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
              if (next != null) ...[
                Text(
                  '${next.name}: day ${tasks.dayNumber(next.id)} is waiting',
                  style: heading(24),
                ),
                const SizedBox(height: 10),
                BeltBar(days: days, thickness: 18),
                const SizedBox(height: 8),
                if (nextBelt != null)
                  Text(
                    '${nextBelt.day - days} days to your ${nextBelt.label.toLowerCase()} belt',
                    style: body(16, color: Palette.muted),
                  ),
                const SizedBox(height: 16),
              ],
              PillButton(
                'Let’s go',
                color: Palette.milk,
                textColor: Palette.ink,
                onTap: () => _go(context, tasks),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
