import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/progress_line.dart';
import '../../../core/widgets/sheet.dart';
import '../../../data/models/task.dart';
import '../../tasks/bloc/tasks_bloc.dart';

enum AfterTick { film, progress, skip }

/// What to do now that the task is ticked. Closing the sheet is the same as
/// Skip.
Future<AfterTick> showTaskSheet(
  BuildContext context,
  TasksState tasks,
  Task task,
) async {
  final days = tasks.doneDays(task.id);
  final belt = Belt.forDays(days);
  final pose = Pose.values.byName(task.icon);
  final choice = await showAppSheet<AfterTick>(
    context,
    builder: (sheet) {
      void close(AfterTick choice) => Navigator.of(sheet).pop(choice);
      return [
        Center(
          child: CoachAvatar(
            pose,
            belt: belt,
            width: CoachAvatar.fit(pose, const Size(190, 164)),
          ),
        ),
        Column(
          spacing: Space.small,
          children: [
            Semantics(
              header: true,
              child: Text(
                task.name,
                textAlign: TextAlign.center,
                style: AppText.title,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: Space.small,
              children: [
                const _Done(),
                Flexible(
                  child: Text(
                    '${dayOfPath(tasks, task)} done',
                    style: AppText.body.copyWith(color: sheet.colors.sub),
                  ),
                ),
              ],
            ),
          ],
        ),
        BeltProgress(days),
        SheetButtons([
          PillButton(
            'Film it',
            icon: AppIcons.camera,
            onTap: () => close(AfterTick.film),
          ),
          PillButton.light(
            'See progress',
            onTap: () => close(AfterTick.progress),
          ),
          PillButton.text('Skip', onTap: () => close(AfterTick.skip)),
        ]),
      ];
    },
  );
  return choice ?? AfterTick.skip;
}

class _Done extends StatelessWidget {
  const _Done();

  @override
  Widget build(BuildContext context) => Container(
    width: Sizes.icon,
    height: Sizes.icon,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: Belt.yellow.color, shape: BoxShape.circle),
    child: const AppIcon(
      AppIcons.check,
      size: 16,
      width: 3,
      color: Palette.ink,
    ),
  );
}
