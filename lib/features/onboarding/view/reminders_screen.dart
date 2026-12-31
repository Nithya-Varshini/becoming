import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/services/reminder_service.dart';
import '../../../core/services/widget_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_switch.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/page_title.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../core/widgets/task_row.dart';
import '../../../data/models/profile.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../../tasks/bloc/tasks_bloc.dart';

/// Which reminders to get, and when. Nothing changes until it is saved.
class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  static const _names = ['Morning', 'Afternoon', 'Evening'];
  static const _avatars = [
    (Pose.mHello, 52.0),
    (Pose.eat, 56.0),
    (Pose.mTired, 64.0),
  ];

  late final bool _first;
  late List<Reminder> _reminders;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileBloc>().state.profile;
    _first = !profile.onboarded;
    _reminders = [
      for (final r in profile.reminders)
        // All of them look off while reminders are turned off.
        r.copyWith(on: r.on && (_first || profile.remindersOn)),
    ];
  }

  void _change(int slot, Reminder reminder) =>
      setState(() => _reminders = [..._reminders]..[slot] = reminder);

  Future<void> _save() async {
    final profile = context.read<ProfileBloc>();
    final wanted = _reminders.any((r) => r.on);
    final allowed =
        wanted && await context.read<ReminderService>().askPermission();
    profile.add(ProfileRemindersSaved(_reminders, on: allowed));
    if (!mounted) return;
    if (wanted && !allowed && !_first) {
      showNote(context, 'Allow notifications in your phone’s settings first.');
      return;
    }
    _leave();
  }

  Future<void> _leave() async {
    if (_first) {
      final canPin = await context.read<WidgetService>().canPin();
      if (!mounted) return;
      canPin ? context.push(AppRoutes.widget) : leaveFirstSteps(context);
    } else {
      context.canPop() ? context.pop() : context.go(AppRoutes.me);
    }
  }

  Future<void> _pickTime(int slot) async {
    final now = _reminders[slot];
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: now.minutes ~/ 60, minute: now.minutes % 60),
    );
    if (picked == null) return;
    _change(
      slot,
      Reminder(on: true, minutes: picked.hour * 60 + picked.minute),
    );
  }

  @override
  Widget build(BuildContext context) => PrecacheAvatars(
    const [(Pose.wink, Belt.white)],
    child: AppPage(
      top: _first
          ? StepBar(
              progress: 6 / 7,
              onBack: context.canPop() ? () => context.pop() : null,
            )
          : TopBar('', onBack: _leave),
      above: Space.large,
      gap: Space.section,
      buttons: [
        PillButton(_first ? 'Turn on reminders' : 'Save', onTap: _save),
        PillButton.text(_first ? 'Not now' : 'Cancel', onTap: _leave),
      ],
      children: [
        const PageTitle('When should I remind you?'),
        Column(
          spacing: Space.small,
          children: [
            for (final (i, reminder) in _reminders.indexed)
              _Slot(
                name: _names[i],
                avatar: _avatars[i],
                reminder: reminder,
                note: i == 2 ? ', if nothing is done' : '',
                onToggle: () => _change(i, reminder.copyWith(on: !reminder.on)),
                onTime: () => _pickTime(i),
              ),
          ],
        ),
        const Spacer(),
        Center(
          child: CoachAvatar(
            Pose.thumbs,
            belt: context.select((TasksBloc b) => b.state.topBelt),
            width: 184,
          ),
        ),
      ],
    ),
  );
}

/// The end of the first steps. Today opens for the first time.
void leaveFirstSteps(BuildContext context) {
  context.read<ProfileBloc>()
    ..add(const ProfileOnboarded())
    ..add(ProfileOpened(context.read<TasksBloc>().state.today));
  context.go(AppRoutes.home);
}

class _Slot extends StatelessWidget {
  const _Slot({
    required this.name,
    required this.avatar,
    required this.reminder,
    required this.note,
    required this.onToggle,
    required this.onTime,
  });

  final String name;
  final (Pose, double) avatar;
  final Reminder reminder;
  final String note;
  final VoidCallback onToggle;
  final VoidCallback onTime;

  @override
  Widget build(BuildContext context) {
    final (pose, width) = avatar;
    return Container(
      constraints: const BoxConstraints(minHeight: 80),
      decoration: BoxDecoration(
        color: context.colors.tile,
        borderRadius: Corners.card,
      ),
      child: Row(
        children: [
          const SizedBox(width: Space.medium),
          SizedBox(
            width: 64,
            child: Center(
              child: CoachAvatar(
                pose,
                belt: Belt.yellow,
                width: width,
                onDark: Theme.of(context).brightness == Brightness.dark,
              ),
            ),
          ),
          Expanded(
            child: Pressable(
              onTap: onTime,
              label: '$name, ${reminder.clock}. Change the time',
              child: Padding(
                padding: const EdgeInsets.all(Space.medium),
                child: NameAndDetail(name, '${reminder.clock}$note'),
              ),
            ),
          ),
          Pressable(
            onTap: onToggle,
            label: '$name reminder',
            selected: reminder.on,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.large,
                vertical: Space.medium,
              ),
              child: AppSwitch(on: reminder.on),
            ),
          ),
        ],
      ),
    );
  }
}
