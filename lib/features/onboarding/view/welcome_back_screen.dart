import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/belt_bar.dart';
import '../../../core/widgets/coach_avatar.dart';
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
    final days = next == null ? 0 : tasks.doneDays(next.id);

    return Screen(
      color: Belt.yellow.color,
      textColor: Palette.ink,
      children: [
        BigTitle('Welcome\nback, $name', size: 46),
        const Spacer(),
        Center(child: CoachAvatar(Pose.wave, belt: tasks.topBelt, width: 310)),
        const Spacer(),
        _RiseIn(
          child: Panel(
            color: Palette.ink,
            textColor: Palette.milk,
            radius: 38,
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (next != null) ...[
                  Text(
                    'Day ${tasks.dayNumber(next.id)} is waiting',
                    style: heading(26),
                  ),
                  const SizedBox(height: 14),
                  BeltBar(days: days, thickness: 18, track: Palette.slate),
                  const SizedBox(height: 14),
                  Text(
                    Belt.toNext(days),
                    style: body(17, color: Palette.mist),
                  ),
                  const SizedBox(height: 14),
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
        ),
      ],
    );
  }
}

/// Comes up a little when the page opens.
class _RiseIn extends StatelessWidget {
  const _RiseIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? child
      : TweenAnimationBuilder(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 450),
          curve: const Cubic(.2, .8, .2, 1),
          builder: (_, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, 26 * (1 - t)),
              child: child,
            ),
          ),
          child: child,
        );
}
