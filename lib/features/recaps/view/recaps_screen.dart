import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_dock.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/flame.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../../tasks/bloc/tasks_bloc.dart';
import 'recap_card.dart';

class RecapsScreen extends StatelessWidget {
  const RecapsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    int clips(Task t) =>
        tasks.entries.where((e) => e.taskId == t.id && e.isFilmed).length;
    final ordered = [...tasks.tasks]
      ..sort((a, b) => clips(b).compareTo(clips(a)));
    final top = ordered.where((t) => clips(t) > 0).firstOrNull;
    final withClips = ordered.where((t) => clips(t) > 0).length;
    final all = tasks.entries.where((e) => e.isFilmed).length;

    return Screen(
      bottom: const AppDock(DockTab.recaps),
      children: [
        SizedBox(
          height: 50,
          child: Row(
            children: [
              const SizedBox(width: 10),
              Expanded(child: Text('Recaps', style: heading(34))),
              StreakChip(
                tasks.streak,
                onTap: () => context.push(AppRoutes.streak),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
        if (top == null)
          const _Empty()
        else
          RecapCard(task: top, entries: tasks.entriesOf(top.id)),
        if (withClips > 1)
          _Line(
            icon: const AppIcon(AppIcons.film, size: 32),
            title: 'Everything together',
            text: '$all clips from all tasks',
            belt: tasks.topBelt,
            onTap: () => context.push(AppRoutes.recapAll),
          ),
        for (final t in ordered)
          if (t != top)
            _Line(
              icon: SmallAvatar(
                t.icon,
                belt: Belt.forDays(tasks.doneDays(t.id)),
                size: 46,
              ),
              title: t.name,
              text: switch (clips(t)) {
                0 => 'No clips yet',
                1 => '1 clip',
                final n => '$n clips',
              },
              belt: Belt.forDays(tasks.doneDays(t.id)),
              onTap: clips(t) == 0
                  ? null
                  : () => context.push(AppRoutes.recap(t.id)),
            ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => Panel(
    color: Belt.teal.color,
    textColor: Palette.ink,
    radius: 38,
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Film a day to start your recap', style: heading(34)),
        const SizedBox(height: 8),
        Text('Your clips play here in order, with your notes.', style: body(17)),
        const SizedBox(height: 18),
        const Center(child: Coach(Mood.thinking, belt: Belt.white, width: 210)),
      ],
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line({
    required this.icon,
    required this.title,
    required this.text,
    required this.belt,
    required this.onTap,
  });

  final Widget icon;
  final String title;
  final String text;
  final Belt belt;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Panel(
    radius: 30,
    padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
    onTap: onTap,
    child: Row(
      children: [
        icon,
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: heading(18),
              ),
              Text(text, style: body(16, color: context.colors.sub)),
            ],
          ),
        ),
        if (onTap != null)
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: belt.color,
              shape: BoxShape.circle,
              border: belt == Belt.white || belt == Belt.black
                  ? Border.all(color: context.colors.sub, width: 1.5)
                  : null,
            ),
            child: PlayMark(
              size: 20,
              color: belt.isDark ? Palette.milk : Palette.ink,
            ),
          ),
      ],
    ),
  );
}
