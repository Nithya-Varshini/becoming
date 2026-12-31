import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/coach_says.dart';
import '../../../core/widgets/path_choice.dart';
import '../../../core/widgets/page_title.dart';
import '../../../core/widgets/pressable.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';

/// For how many days the task goes on.
class PathScreen extends StatefulWidget {
  const PathScreen({super.key, required this.task});

  final Task task;

  @override
  State<PathScreen> createState() => _PathScreenState();
}

class _PathScreenState extends State<PathScreen> {
  late int _days = widget.task.pathDays;

  @override
  Widget build(BuildContext context) {
    final first = !context.select((ProfileBloc b) => b.state.profile.onboarded);
    return PrecacheAvatars(
      const [(Pose.study, Belt.white)],
      child: AppPage(
        top: StepBar(
          progress: first ? 4 / 7 : 2 / 3,
          onBack: () => context.pop(),
        ),
        above: Space.large,
        gap: Space.section,
        buttons: [
          PillButton(
            'Next',
            onTap: () => context.push(
              AppRoutes.goals,
              extra: widget.task.copyWith(pathDays: _days),
            ),
          ),
        ],
        children: [
          const PageTitle('For how many days?'),
          const CoachSays(
            'This is how long you want to keep the task going. Not sure? '
            'Start with 100 days.',
            pose: Pose.think,
            width: 96,
          ),
          PathChoice(
            days: _days,
            onChanged: (days) => setState(() => _days = days),
          ),
        ],
      ),
    );
  }
}
