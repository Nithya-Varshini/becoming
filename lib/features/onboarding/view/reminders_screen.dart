import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/services/reminder_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/coach.dart';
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
    return Screen(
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
        const BigTitle('When should I nudge you?'),
        const Spacer(),
        const Center(child: Coach(Mood.wink, belt: Belt.white, width: 210)),
        Panel(
          color: Palette.ink,
          radius: 40,
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              for (final (i, r) in profile.reminders.indexed) ...[
                if (i > 0) const SizedBox(height: 8),
                _Slot(
                  name: _names[i],
                  reminder: r,
                  note: i == 2 ? ', only if nothing is done' : '',
                  onToggle: () => context.read<ProfileBloc>().add(
                    ProfileReminderChanged(i, r.copyWith(on: !r.on)),
                  ),
                  onTime: () => _pickTime(context, i, r),
                ),
              ],
            ],
          ),
        ),
        if (!profile.onboarded) const StepDots(5),
        PillButton(
          profile.remindersOn ? 'Save' : 'Turn on reminders',
          color: Palette.ink,
          textColor: Palette.milk,
          onTap: () => _turnOn(context),
        ),
        PillButton(
          profile.remindersOn ? 'Turn off' : 'Not now',
          height: 46,
          color: Colors.transparent,
          textColor: Palette.ink,
          onTap: () => _turnOff(context),
        ),
      ],
    );
  }

  void _leaveQuietly(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.me);
}

class _Slot extends StatelessWidget {
  const _Slot({
    required this.name,
    required this.reminder,
    required this.note,
    required this.onToggle,
    required this.onTime,
  });

  final String name;
  final Reminder reminder;
  final String note;
  final VoidCallback onToggle;
  final VoidCallback onTime;

  @override
  Widget build(BuildContext context) {
    final on = reminder.on;
    final text = on ? Palette.ink : Palette.milk;
    return Container(
      constraints: const BoxConstraints(minHeight: 74),
      padding: const EdgeInsets.fromLTRB(20, 8, 14, 8),
      decoration: BoxDecoration(
        color: on ? Palette.milk : Palette.slate,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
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
