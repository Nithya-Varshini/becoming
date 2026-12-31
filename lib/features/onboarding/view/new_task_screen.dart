import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/avatar_grid.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/coach_says.dart';
import '../../../core/widgets/page_title.dart';
import '../../../core/widgets/pressable.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../../tasks/bloc/tasks_bloc.dart';

/// The name and the avatar of a new task.
class NewTaskScreen extends StatefulWidget {
  const NewTaskScreen({super.key});

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {
  /// Made once, so going back and on again doesn't add the task twice.
  final _id = '${DateTime.now().millisecondsSinceEpoch}';
  final _name = TextEditingController();
  String _icon = taskIcons.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _next({required bool first}) {
    FocusScope.of(context).unfocus();
    context.push(
      first ? AppRoutes.beltsIntro : AppRoutes.path,
      extra: Task(
        id: _id,
        name: _name.text.trim(),
        icon: _icon,
        pathDays: Belt.black.day,
        startDay: context.read<TasksBloc>().state.today,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final first = !context.select((ProfileBloc b) => b.state.profile.onboarded);
    final ready = _name.text.trim().isNotEmpty;
    return PrecacheAvatars(
      const [(Pose.thumbs, Belt.white), (Pose.think, Belt.white)],
      child: AppPage(
        top: StepBar(
          progress: first ? 2 / 7 : 1 / 3,
          onBack: context.canPop() ? () => context.pop() : null,
        ),
        above: Space.large,
        gap: Space.section,
        buttons: [
          PillButton('Next', onTap: ready ? () => _next(first: first) : null),
        ],
        children: [
          PageTitle(first ? 'Create your first task' : 'Create a new task'),
          const CoachSays(
            'Write one small thing you’ll do every day, then pick an avatar '
            'for it. You can use the same avatar for many tasks.',
            pose: Pose.mCheer,
            width: 100,
          ),
          AppField(
            controller: _name,
            name: 'Task name',
            hint: 'Enter new task',
            maxLength: 28,
            onChanged: (_) => setState(() {}),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.medium,
            children: [
              Semantics(
                header: true,
                child: Text('Pick an avatar', style: AppText.section),
              ),
              AvatarGrid(
                selected: _icon,
                onPicked: (icon) => setState(() => _icon = icon),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
