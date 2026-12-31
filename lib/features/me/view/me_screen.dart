import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_dock.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/profile.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../../tasks/bloc/tasks_bloc.dart';

class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  Future<void> _rename(BuildContext context, String now) async {
    final bloc = context.read<ProfileBloc>();
    final name = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.colors.tile,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(38)),
      ),
      builder: (_) => _RenameSheet(name: now),
    );
    if (name != null && name.isNotEmpty) bloc.add(ProfileNamed(name));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final profile = context.watch<ProfileBloc>().state.profile;
    final tasks = context.watch<TasksBloc>().state;
    final start = tasks.tasks.isEmpty
        ? null
        : tasks.tasks
              .map((t) => t.startDay)
              .reduce((a, b) => a.isBefore(b) ? a : b);
    final days = start == null ? 0 : daysBetween(start, tasks.today) + 1;

    return Screen(
      bottom: const AppDock(DockTab.me),
      children: [
        SizedBox(
          height: 50,
          child: Row(
            children: [
              const SizedBox(width: 10),
              Expanded(
                child: Pressable(
                  onTap: () => _rename(context, profile.name),
                  label: '${profile.name}. Change your name',
                  child: Text(
                    profile.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: heading(34),
                  ),
                ),
              ),
              StreakChip(
                tasks.streak,
                onTap: () => context.push(AppRoutes.streak),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
        Panel(
          color: Belt.yellow.color,
          textColor: Palette.ink,
          radius: 38,
          padding: const EdgeInsets.fromLTRB(22, 16, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      child: Text(
                        days == 1 ? '1 day' : '${withComma(days)} days',
                        style: heading(44),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      start == null
                          ? 'Add your first task'
                          : 'becoming, since\n${longDate(start)}',
                      style: body(17, weight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              Coach(Mood.happy, belt: tasks.topBelt, width: 140),
            ],
          ),
        ),
        if (tasks.tasks.isNotEmpty)
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              children: [
                for (final t in tasks.tasks)
                  _TaskLine(task: t, days: tasks.doneDays(t.id)),
              ],
            ),
          ),
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Column(
            children: [
              _Setting(
                title: 'Reminders',
                onTap: () => context.push(AppRoutes.reminders),
                trailing: Text(
                  _reminders(profile),
                  style: body(16, color: c.sub),
                ),
              ),
              Divider(height: 1, thickness: 1.5, color: c.line),
              _Setting(
                title: 'Dark mode',
                trailing: Switch(
                  value: profile.darkMode,
                  activeThumbColor: c.onText,
                  activeTrackColor: c.on,
                  onChanged: (on) => context.read<ProfileBloc>().add(
                    ProfileDarkModeChanged(on: on),
                  ),
                ),
              ),
              Divider(height: 1, thickness: 1.5, color: c.line),
              _Setting(
                title: 'Share usage and crashes',
                trailing: Switch(
                  value: profile.shareUsage,
                  activeThumbColor: c.onText,
                  activeTrackColor: c.on,
                  onChanged: (on) => context.read<ProfileBloc>().add(
                    ProfileShareUsageChanged(on: on),
                  ),
                ),
              ),
              Divider(height: 1, thickness: 1.5, color: c.line),
              _Setting(
                title: 'Privacy policy',
                onTap: () => context.push(AppRoutes.privacy),
                trailing: Text('Read', style: body(16, color: c.sub)),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
          child: Text(
            'Your tasks, notes and clips stay on this phone. If you delete the app, your days and clips are deleted too.',
            textAlign: TextAlign.center,
            style: body(15, color: c.sub),
          ),
        ),
        if (kDebugMode)
          PillButton(
            'Shared pieces (debug)',
            onTap: () => context.push(AppRoutes.pieces),
            color: c.dock,
            textColor: c.text,
          ),
      ],
    );
  }

  String _reminders(Profile p) {
    final on = [
      for (final r in p.reminders)
        if (r.on) r.clock,
    ];
    return !p.remindersOn || on.isEmpty ? 'Off' : on.join(', ');
  }
}

class _TaskLine extends StatelessWidget {
  const _TaskLine({required this.task, required this.days});

  final Task task;
  final int days;

  @override
  Widget build(BuildContext context) {
    final belt = Belt.forDays(days);
    return Pressable(
      onTap: () => context.push(AppRoutes.task(task.id)),
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            SmallAvatar(task.icon, belt: belt, size: 40),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                task.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: body(17, weight: FontWeight.w500),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              task.paused ? 'Paused' : (days == 1 ? '1 day' : '$days days'),
              style: body(16, color: context.colors.sub),
            ),
            const SizedBox(width: 12),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: belt.color,
                border: belt == Belt.white || belt == Belt.black
                    ? Border.all(color: context.colors.sub, width: 1.5)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Setting extends StatelessWidget {
  const _Setting({required this.title, required this.trailing, this.onTap});

  final String title;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final line = SizedBox(
      height: 56,
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: body(17, weight: FontWeight.w500)),
          ),
          trailing,
        ],
      ),
    );
    return onTap == null ? line : Pressable(onTap: onTap, child: line);
  }
}

class _RenameSheet extends StatefulWidget {
  const _RenameSheet({required this.name});

  final String name;

  @override
  State<_RenameSheet> createState() => _RenameSheetState();
}

class _RenameSheetState extends State<_RenameSheet> {
  late final _name = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        28,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LineField(
              controller: _name,
              label: 'Your name',
              hint: 'Your name',
              size: 28,
              autofocus: true,
              maxLength: 16,
              action: TextInputAction.done,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 22),
            PillButton(
              'Save',
              color: c.on,
              textColor: c.onText,
              onTap: _name.text.trim().isEmpty
                  ? null
                  : () => Navigator.of(context).pop(_name.text.trim()),
            ),
          ],
        ),
      ),
    );
  }
}
