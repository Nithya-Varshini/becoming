import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/belt_drawing.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/coach_says.dart';
import '../../../core/widgets/page_title.dart';
import '../../../core/widgets/pressable.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';

/// What the belts are. Shown once, before choosing the number of days.
class BeltsIntroScreen extends StatelessWidget {
  const BeltsIntroScreen({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) => PrecacheAvatars(
    const [(Pose.think, Belt.white)],
    child: AppPage(
      top: StepBar(progress: 3 / 7, onBack: () => context.pop()),
      above: Space.large,
      gap: Space.section,
      buttons: [
        PillButton(
          'Next',
          onTap: () => context.push(AppRoutes.path, extra: task),
        ),
      ],
      children: [
        const PageTitle('Earn six belts'),
        const CoachSays(
          'Every task starts with a white belt. Keep going and it changes '
          'colour, so you always see how far you’ve come.',
          pose: Pose.thumbs,
          width: 100,
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: Space.large),
          decoration: BoxDecoration(
            color: context.colors.tile,
            borderRadius: Corners.card,
          ),
          child: Column(
            children: [for (final belt in Belt.values) _row(context, belt)],
          ),
        ),
      ],
    ),
  );

  Widget _row(BuildContext context, Belt belt) => Container(
    constraints: const BoxConstraints(minHeight: Sizes.button),
    decoration: BoxDecoration(
      border: belt == Belt.values.last
          ? null
          : Border(bottom: BorderSide(color: context.colors.line)),
    ),
    child: Row(
      spacing: Space.large,
      children: [
        BeltDrawing(belt, width: BeltDrawing.long),
        Expanded(child: Text(belt.label, style: AppText.name)),
        Text(
          'Day ${withComma(belt.day)}',
          style: AppText.detail.copyWith(color: context.colors.sub),
        ),
      ],
    ),
  );
}
