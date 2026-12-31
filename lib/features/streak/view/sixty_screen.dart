import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/moment_page.dart';
import '../../../core/widgets/pressable.dart';
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';

/// The day the flame gets blue in it.
class SixtyScreen extends StatelessWidget {
  const SixtyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final belt = context.select<TasksBloc, TasksState>((b) => b.state).topBelt;
    void leave() =>
        context.go(afterSixty(context.read<TasksBloc>().state.completion));

    return MomentPage(
      color: AppColors.dark.ground,
      textColor: Palette.milk,
      onLeave: leave,
      above: Padding(
        padding: const EdgeInsets.only(top: Space.bottom),
        child: Column(
          children: [
            const Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomCenter,
                child: LivingFlame(FlameLook.blue, size: 224),
              ),
            ),
            // Its feet are a little behind the sheet.
            Transform.translate(
              offset: const Offset(0, Space.tiny),
              child: CoachAvatar(
                Pose.excited,
                belt: belt,
                width: 188,
                shadow: false,
              ),
            ),
          ],
        ),
      ),
      sheetTop: 40,
      buttons: [PillButton('Keep going', onTap: leave)],
      children: const [
        CenteredTitle(
          '60 days in a row',
          'Your flame has blue in it now. It stays as long as your streak does.',
        ),
      ],
    );
  }
}
