import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/app_switch.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/link_card.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../core/widgets/sheet.dart';
import '../../../core/widgets/task_row.dart';
import '../../../core/widgets/user_picture.dart';
import '../../../router/app_router.dart';
import '../../profile/bloc/profile_bloc.dart';
import '../../tasks/bloc/tasks_bloc.dart';

/// You: the picture and name, the tasks, and the settings.
class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileBloc>().state.profile;
    final tasks = context.watch<TasksBloc>().state;
    void change(ProfileEvent event) => context.read<ProfileBloc>().add(event);

    return AppPage(
      top: TitleBar(
        'You',
        trailing: StreakChip(
          tasks.streak,
          onTap: () => context.push(AppRoutes.streak),
        ),
      ),
      gap: Space.section,
      children: [
        _AboutYou(tasks),
        if (tasks.tasks.isNotEmpty)
          Section(
            'Your tasks',
            children: [
              LinkCard(
                lines: false,
                children: [
                  for (final t in tasks.tasks)
                    LinkRow(
                      t.name,
                      picture: TaskPicture(
                        t.icon,
                        belt: Belt.forDays(tasks.doneDays(t.id)),
                        size: 40,
                        inside: 34,
                      ),
                      detail: dayOrBack(tasks, t),
                      onTap: () => context.push(AppRoutes.task(t.id)),
                    ),
                ],
              ),
            ],
          ),
        Section(
          'Settings',
          children: [
            LinkCard(
              children: [
                LinkRow(
                  'Reminders',
                  detail: profile.reminderTimes,
                  onTap: () => context.push(AppRoutes.reminders),
                ),
                LinkRow(
                  'Dark mode',
                  end: AppSwitch(on: profile.darkMode),
                  isOn: profile.darkMode,
                  onTap: () =>
                      change(ProfileDarkModeChanged(on: !profile.darkMode)),
                ),
                LinkRow(
                  'Share usage and crashes',
                  end: AppSwitch(on: profile.shareUsage),
                  isOn: profile.shareUsage,
                  onTap: () =>
                      change(ProfileShareUsageChanged(on: !profile.shareUsage)),
                ),
                LinkRow(
                  'Privacy policy',
                  onTap: () => context.push(AppRoutes.privacy),
                ),
              ],
            ),
          ],
        ),
        Text(
          'Your tasks, notes, clips and photos stay on this phone. If you delete the app, they are deleted too.',
          textAlign: TextAlign.center,
          style: AppText.detail.copyWith(color: context.colors.sub),
        ),
        if (kDebugMode)
          PillButton.text(
            'Shared pieces (debug)',
            onTap: () => context.push(AppRoutes.pieces),
          ),
      ],
    );
  }
}

/// The picture, the name and how long ago the first task started.
class _AboutYou extends StatelessWidget {
  const _AboutYou(this.tasks);

  final TasksState tasks;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final profile = context.watch<ProfileBloc>().state.profile;
    final bloc = context.read<ProfileBloc>();
    final start = tasks.tasks.isEmpty
        ? null
        : tasks.tasks
              .map((t) => t.startDay)
              .reduce((a, b) => a.isBefore(b) ? a : b);
    final days = start == null ? 0 : daysBetween(start, tasks.today) + 1;
    final sub = AppText.detail.copyWith(color: c.sub);

    return Panel(
      child: Row(
        spacing: Space.large,
        children: [
          Pressable(
            label: 'Change your picture',
            onTap: () async {
              final face = await _pickFace(context, now: profile.face);
              if (face != null) bloc.add(ProfileFacePicked(face.name));
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                UserPicture(
                  Face.named(profile.face),
                  belt: tasks.topBelt,
                  size: 96,
                  ring: 3,
                ),
                Positioned(
                  right: -Space.tiny,
                  bottom: -Space.tiny,
                  child: Container(
                    width: Sizes.tick,
                    height: Sizes.tick,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: c.on,
                      shape: BoxShape.circle,
                    ),
                    child: AppIcon(AppIcons.pencil, size: 16, color: c.onText),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Pressable(
                  label: '${profile.name}. Change your name',
                  onTap: () async {
                    final name = await showAppSheet<String>(
                      context,
                      builder: (_) => [_Rename(profile.name)],
                    );
                    if (name != null) bloc.add(ProfileNamed(name));
                  },
                  child: Text(
                    profile.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.title,
                  ),
                ),
                const SizedBox(height: Space.tiny),
                if (start == null)
                  Text('Add your first task', style: sub)
                else ...[
                  Text(
                    '${withComma(days)} ${days == 1 ? 'day' : 'days'} of becoming',
                    style: sub,
                  ),
                  Text('Since ${longDate(start)}', style: sub),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<Face?> _pickFace(BuildContext context, {required String now}) =>
      showAppSheet<Face>(
        context,
        builder: (sheet) => [
          Semantics(
            header: true,
            child: Text('Pick your picture', style: AppText.title),
          ),
          Column(
            spacing: Space.large,
            children: [
              for (var row = 0; row < Face.values.length; row += 3)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    for (final face in Face.values.skip(row).take(3))
                      _FaceChoice(
                        face,
                        on: face.name == now,
                        onTap: () => Navigator.of(sheet).pop(face),
                      ),
                  ],
                ),
            ],
          ),
          Text(
            'The ring around it is your highest belt.',
            textAlign: TextAlign.center,
            style: AppText.detail.copyWith(color: sheet.colors.sub),
          ),
        ],
      );
}

class _FaceChoice extends StatelessWidget {
  const _FaceChoice(this.face, {required this.on, required this.onTap});

  final Face face;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    label: 'Picture ${face.index + 1}',
    selected: on,
    onTap: onTap,
    child: Container(
      width: 104,
      height: 104,
      padding: const EdgeInsets.all(Space.tiny),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: on ? context.colors.text : Colors.transparent,
          width: 2,
        ),
      ),
      child: ClipOval(
        child: ColoredBox(
          color: face.color,
          child: Image.asset(face.asset, excludeFromSemantics: true),
        ),
      ),
    ),
  );
}

class _Rename extends StatefulWidget {
  const _Rename(this.name);

  final String name;

  @override
  State<_Rename> createState() => _RenameState();
}

class _RenameState extends State<_Rename> {
  late final _name = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = _name.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.section,
      children: [
        AppField(
          controller: _name,
          label: 'Your name',
          hint: 'Your name',
          maxLength: 16,
          onChanged: (_) => setState(() {}),
        ),
        PillButton(
          'Save',
          onTap: name.isEmpty ? null : () => Navigator.of(context).pop(name),
        ),
      ],
    );
  }
}
