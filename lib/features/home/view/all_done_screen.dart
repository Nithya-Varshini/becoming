import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/moment_page.dart';
import '../../../core/widgets/page_title.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/task_row.dart';
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';
import 'today_scene.dart';

/// Comes by itself after the last task of the day.
class AllDoneScreen extends StatelessWidget {
  const AllDoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final active = tasks.active;
    final filmed = active
        .where((t) => tasks.entry(t.id, tasks.today)?.isFilmed ?? false)
        .length;
    void leave() => context.go(AppRoutes.home);

    return MomentPage(
      color: Palette.nightSky,
      textColor: Palette.milk,
      onLeave: leave,
      trailing: StreakChip(
        tasks.streak,
        onTap: () => context.push(AppRoutes.streak),
      ),
      behind: const TodayScene(night: true, highSky: true),
      above: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.bottomCenter,
        child: CoachAvatar(
          Pose.sleep,
          belt: tasks.topBelt,
          width: 272,
          onDark: true,
        ),
      ),
      aboveSheet: Space.section,
      sheetColor: AppColors.dark.ground,
      sheetTop: Space.bottom,
      buttons: [
        PillButton(
          'Good night',
          color: Palette.milk,
          textColor: Palette.ink,
          onTap: leave,
        ),
      ],
      children: [
        CenteredTitle(
          'All done. Sleep well.',
          '${tasks.doneToday} of ${active.length} done today, ${filmed == 0 ? 'none' : filmed} filmed',
          textColor: Palette.muted,
        ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: Space.medium,
          runSpacing: Space.small,
          children: [
            for (final t in active)
              TaskPicture(t.icon, belt: Belt.forDays(tasks.doneDays(t.id))),
          ],
        ),
        if (active.isNotEmpty)
          Column(
            children: [
              Text(
                'First thing tomorrow',
                style: AppText.detail.copyWith(color: Palette.muted),
              ),
              PageTitle(
                active.first.name,
                center: true,
                isHeader: false,
                style: AppText.section,
              ),
            ],
          ),
      ],
    );
  }
}
