import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/services/media_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/clip_view.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/moment_page.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../core/widgets/sheet.dart';
import '../../../core/widgets/task_row.dart';
import '../../../data/models/entry.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../bloc/tasks_bloc.dart';
import 'past_days_screen.dart';

/// One past day: its clip, its note and the first day below it.
class DayScreen extends StatefulWidget {
  const DayScreen({super.key, required this.taskId, required this.dayKey});

  final String taskId;

  /// Like 2026-12-29.
  final String dayKey;

  @override
  State<DayScreen> createState() => _DayScreenState();
}

class _DayScreenState extends State<DayScreen> {
  late DateTime _day = parseDay(widget.dayKey);

  void _leave() => context.canPop() ? context.pop() : context.go(AppRoutes.me);

  Future<void> _toAlbum(Entry entry) async {
    final what = entry.isPhoto ? 'photo' : 'clip';
    String text;
    try {
      final saved = await context.read<MediaService>().copyToAlbum(
        entry.clip!,
        isPhoto: entry.isPhoto,
      );
      text = saved
          ? 'Saved to your album'
          : 'Allow the album to save ${what}s there';
    } catch (_) {
      text = 'The $what couldn’t be saved to your album';
    }
    if (mounted) showNote(context, text);
  }

  /// For a task that was ticked by mistake.
  Future<void> _undo(Entry entry) async {
    if (entry.isFilmed) {
      final sure = await showAppSheet<bool>(
        context,
        handle: false,
        builder: (sheet) => [
          const Center(
            child: CoachAvatar(Pose.sad, belt: Belt.yellow, width: 152),
          ),
          CenteredTitle(
            'Not done today?',
            'The ${entry.isPhoto ? 'photo' : 'clip'} of today goes too.',
          ),
          SheetButtons([
            PillButton('Keep it', onTap: () => Navigator.of(sheet).pop(false)),
            PillButton.text(
              'Not done today',
              onTap: () => Navigator.of(sheet).pop(true),
            ),
          ]),
        ],
      );
      if (sure != true || !mounted) return;
    }
    context.read<TasksBloc>().add(TaskUndone(entry.taskId, entry.day));
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final task = tasks.task(widget.taskId);
    final entries = tasks.entriesOf(widget.taskId);
    final index = entries.indexWhere((e) => e.day == _day);
    if (task == null || index < 0) {
      return AppPage(
        top: TopBar('', onBack: _leave),
        children: const [],
      );
    }
    final entry = entries[index];
    final first = entries.where((e) => e.isFilmed).firstOrNull;
    void show(Entry e) => setState(() => _day = e.day);

    return AppPage(
      top: TopBar(
        'Day ${withComma(index + 1)}',
        onBack: _leave,
        trailing: [
          if (entry.isFilmed)
            RoundButton(
              AppIcons.down,
              label: 'Save to album',
              onTap: () => _toAlbum(entry),
            ),
        ],
      ),
      buttons: [
        ButtonPair(
          PillButton.light(
            'Earlier',
            onTap: index == 0 ? null : () => show(entries[index - 1]),
          ),
          PillButton.light(
            'Later',
            onTap: index == entries.length - 1
                ? null
                : () => show(entries[index + 1]),
          ),
        ),
      ],
      children: [
        SizedBox(
          height: 400,
          child: ClipRRect(
            borderRadius: Corners.card,
            child: _Picture(entry, task: task, belt: Belt.forDays(index + 1)),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.tiny,
          children: [
            Text(
              longDate(entry.day),
              style: AppText.detail.copyWith(color: context.colors.sub),
            ),
            if (entry.note.isNotEmpty)
              Text('“${entry.note}”', style: AppText.section),
          ],
        ),
        if (first != null && first != entry)
          _FirstDay(
            first,
            number: entries.indexOf(first) + 1,
            onTap: () => show(first),
          ),
        if (entry.day == tasks.today)
          PillButton.text('Not done today', onTap: () => _undo(entry)),
      ],
    );
  }
}

/// The clip or photo, or the coach when the day wasn't filmed.
class _Picture extends StatelessWidget {
  const _Picture(this.entry, {required this.task, required this.belt});

  final Entry entry;
  final Task task;
  final Belt belt;

  @override
  Widget build(BuildContext context) {
    final clip = entry.clip;
    if (clip != null) {
      return entry.isPhoto
          ? PhotoView(clip)
          : ClipPlayer(key: ValueKey(clip), clip: clip, thumb: entry.thumb);
    }
    final pose = Pose.values.byName(task.icon);
    return ColoredBox(
      color: belt.color,
      child: Center(
        child: CoachAvatar(
          pose,
          key: ValueKey(belt),
          belt: belt,
          width: CoachAvatar.fit(pose, const Size(232, 232)),
        ),
      ),
    );
  }
}

class _FirstDay extends StatelessWidget {
  const _FirstDay(this.entry, {required this.number, required this.onTap});

  final Entry entry;
  final int number;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.all(Space.medium),
    onTap: onTap,
    child: Row(
      spacing: Space.medium,
      children: [
        DayPicture(entry, number: number),
        Expanded(
          child: NameAndDetail(
            'You on day ${withComma(number)}',
            '${entry.day.day} ${monthNames[entry.day.month - 1]}',
          ),
        ),
        CoachAvatar(Pose.wave, belt: Belt.forDays(number), width: 84),
      ],
    ),
  );
}
