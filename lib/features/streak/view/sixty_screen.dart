import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';

/// The day the flame gets blue in it.
class SixtyScreen extends StatelessWidget {
  const SixtyScreen({super.key});

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _leave(context);
    },
    child: Screen(
      color: AppColors.dark.ground,
      textColor: Palette.milk,
      gap: 0,
      children: [
        const SizedBox(height: 20),
        Text(
          '60 days in a row',
          textAlign: TextAlign.center,
          style: heading(42, color: Belt.yellow.color),
        ),
        const Spacer(),
        const Center(child: LivingFlame(FlameLook.blue, size: 240)),
        const Spacer(),
        Stack(
          children: [
            Padding(
              // The coach looks over the edge of the card.
              padding: const EdgeInsets.only(top: 126),
              child: Panel(
                color: Palette.milk,
                textColor: Palette.ink,
                radius: 38,
                padding: const EdgeInsets.fromLTRB(22, 36, 22, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Your flame has blue in it now', style: heading(32)),
                    const SizedBox(height: 12),
                    Text(
                      'Blue is the hottest part of a flame. It stays as long as your streak does.',
                      style: body(17, color: AppColors.light.sub),
                    ),
                    const SizedBox(height: 24),
                    PillButton(
                      'Keep going',
                      color: Palette.ink,
                      textColor: Palette.milk,
                      onTap: () => _leave(context),
                    ),
                  ],
                ),
              ),
            ),
            const Align(
              alignment: Alignment.topCenter,
              child: CoachPicture.peek(width: 264),
            ),
          ],
        ),
      ],
    ),
  );

  void _leave(BuildContext context) =>
      context.go(afterSixty(context.read<TasksBloc>().state.completion));
}
