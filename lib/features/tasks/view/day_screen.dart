import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/services/media_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/clip_view.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/entry.dart';
import '../../../router/app_router.dart';
import '../bloc/tasks_bloc.dart';

/// One past day: its clip, its note and the first day beside it.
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

  void _leave() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.home);

  Future<void> _toAlbum(String clip, {required bool isPhoto}) async {
    String text;
    try {
      final saved = await context.read<MediaService>().copyToAlbum(
        clip,
        isPhoto: isPhoto,
      );
      text = saved
          ? 'Saved to your album'
          : 'Allow the album to save clips there';
    } catch (_) {
      text = 'The clip couldn’t be saved to your album';
    }
    if (mounted) showNote(context, text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tasks = context.watch<TasksBloc>().state;
    final entries = tasks.entriesOf(widget.taskId);
    final index = entries.indexWhere((e) => e.day == _day);
    if (index < 0) return Screen(children: [TopBar('', onBack: _leave)]);

    final entry = entries[index];
    final belt = Belt.forDays(index + 1);
    final clip = entry.clip;
    final first = entries.firstWhere((e) => e.isFilmed, orElse: () => entry);

    return Screen(
      children: [
        TopBar(
          longDate(entry.day),
          onBack: _leave,
          trailing: [
            if (clip != null)
              RoundButton(
                AppIcons.down,
                label: 'Save to album',
                color: c.tile,
                iconColor: c.text,
                onTap: () => _toAlbum(clip, isPhoto: entry.isPhoto),
              ),
          ],
        ),
        AspectRatio(
          aspectRatio: 370 / 404,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(38),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (clip != null && entry.isPhoto)
                  PhotoView(clip)
                else if (clip != null)
                  ClipPlayer(
                    key: ValueKey(clip),
                    clip: clip,
                    thumb: entry.thumb,
                  )
                else
                  ColoredBox(
                    color: belt.color,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: Coach(Mood.happy, belt: belt, width: 230),
                      ),
                    ),
                  ),
                Positioned(
                  left: 14,
                  top: 14,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 6),
                    decoration: BoxDecoration(
                      color: clip == null ? Palette.ink : belt.color,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Day ${index + 1}',
                      style: heading(
                        42,
                        color: clip == null || belt.isDark
                            ? Palette.milk
                            : Palette.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (entry.note.isNotEmpty)
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            child: Text(
              '“${entry.note}”',
              style: body(21, weight: FontWeight.w500),
            ),
          ),
        if (first != entry && first.isFilmed)
          _FirstClip(
            entry: first,
            number: entries.indexOf(first) + 1,
            onTap: () => setState(() => _day = first.day),
          ),
        const Spacer(),
        Row(
          children: [
            Expanded(
              child: PillButton(
                'Day before',
                color: c.dock,
                textColor: c.text,
                onTap: index == 0
                    ? null
                    : () => setState(() => _day = entries[index - 1].day),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: PillButton(
                'Day after',
                color: c.dock,
                textColor: c.text,
                onTap: index == entries.length - 1
                    ? null
                    : () => setState(() => _day = entries[index + 1].day),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FirstClip extends StatelessWidget {
  const _FirstClip({
    required this.entry,
    required this.number,
    required this.onTap,
  });

  final Entry entry;
  final int number;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.all(12),
    onTap: onTap,
    child: Row(
      children: [
        SizedBox.square(dimension: 92, child: ClipThumb(entry.thumb)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('You on day $number', style: heading(21)),
              Text(
                longDate(entry.day),
                style: body(16, color: context.colors.sub),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
