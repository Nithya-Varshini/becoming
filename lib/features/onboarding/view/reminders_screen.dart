import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/services/reminder_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/profile.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../../tasks/bloc/tasks_bloc.dart';
import 'step_dots.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  static const _names = ['Morning', 'Afternoon', 'Evening'];
  static const _avatars = [
    (Pose.mHello, 62.0),
    (Pose.eat, 66.0),
    (Pose.mTired, 76.0),
  ];

  Future<void> _turnOn(BuildContext context) async {
    final profile = context.read<ProfileBloc>();
    final allowed = await context.read<ReminderService>().askPermission();
    profile.add(ProfileRemindersSwitched(on: allowed));
    if (!context.mounted) return;
    if (!allowed && profile.state.profile.onboarded) {
      showNote(context, 'Allow notifications in your phone’s settings first.');
      return;
    }
    _leave(context);
  }

  void _turnOff(BuildContext context) {
    context.read<ProfileBloc>().add(const ProfileRemindersSwitched(on: false));
    _leave(context);
  }

  void _leave(BuildContext context) {
    final profile = context.read<ProfileBloc>();
    if (profile.state.profile.onboarded) {
      context.canPop() ? context.pop() : context.go(AppRoutes.me);
      return;
    }
    profile
      ..add(const ProfileOnboarded())
      ..add(ProfileOpened(context.read<TasksBloc>().state.today));
    context.go(AppRoutes.home);
  }

  Future<void> _pickTime(BuildContext context, int slot, Reminder r) async {
    final bloc = context.read<ProfileBloc>();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: r.minutes ~/ 60, minute: r.minutes % 60),
    );
    if (picked == null) return;
    bloc.add(
      ProfileReminderChanged(
        slot,
        Reminder(on: true, minutes: picked.hour * 60 + picked.minute),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileBloc>().state.profile;
    return PrecacheAvatars(
      const [(Pose.excited, Belt.white), (Pose.happy, Belt.white)],
      child: Screen(
        color: Belt.orange.color,
        textColor: Palette.ink,
        children: [
          if (profile.onboarded)
            TopBar(
              '',
              onBack: () => _leaveQuietly(context),
              buttonColor: Palette.ink,
              iconColor: Palette.milk,
            ),
          const BigTitle('When should\nI nudge you?'),
          const Spacer(),
          Column(
            children: [
              CoachAvatar(
                Pose.thumbs,
                belt: context.select((TasksBloc b) => b.state.topBelt),
                width: 218,
              ),
              Panel(
                color: Palette.ink,
                radius: 42,
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    for (final (i, r) in profile.reminders.indexed) ...[
                      if (i > 0) const SizedBox(height: 8),
                      _Slot(
                        name: _names[i],
                        avatar: _avatars[i],
                        reminder: r,
                        note: i == 2 ? ', if nothing is done' : '',
                        onToggle: () => context.read<ProfileBloc>().add(
                          ProfileReminderChanged(i, r.copyWith(on: !r.on)),
                        ),
                        onTime: () => _pickTime(context, i, r),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const Spacer(),
          if (!profile.onboarded) const StepDots(5),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PillButton(
                profile.remindersOn ? 'Save' : 'Turn on reminders',
                color: Palette.ink,
                textColor: Palette.milk,
                onTap: () => _turnOn(context),
              ),
              const SizedBox(height: 4),
              PillButton(
                profile.remindersOn ? 'Turn off' : 'Not now',
                height: 44,
                color: Colors.transparent,
                textColor: Palette.ink,
                onTap: () => _turnOff(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _leaveQuietly(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.me);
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
    final on = reminder.on;
    final text = on ? Palette.ink : Palette.milk;
    final (pose, width) = avatar;
    return Container(
      constraints: const BoxConstraints(minHeight: 88),
      padding: const EdgeInsets.fromLTRB(14, 8, 13, 8),
      decoration: BoxDecoration(
        color: on ? Palette.milk : Palette.slate,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 76,
            child: Center(
              child: CoachAvatar(
                pose,
                belt: Belt.yellow,
                width: width,
                onDark: !on,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Pressable(
              onTap: onTime,
              label: '$name, ${reminder.clock}. Change the time',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: heading(21, color: text)),
                  Text('${reminder.clock}$note', style: body(16, color: text)),
                ],
              ),
            ),
          ),
          Pressable(
            onTap: onToggle,
            label: '$name reminder',
            selected: on,
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              child: Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: text, width: 2),
                ),
                child: on
                    ? AppIcon(AppIcons.check, size: 20, width: 2.8, color: text)
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
