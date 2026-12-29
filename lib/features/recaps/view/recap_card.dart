import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/clip_view.dart';
import '../../../core/widgets/coach.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/entry.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';

/// The large recap of one task.
class RecapCard extends StatelessWidget {
  const RecapCard({super.key, required this.task, required this.entries});

  final Task task;

  /// The finished days of the task, oldest first.
  final List<Entry> entries;

  @override
  Widget build(BuildContext context) {
    final belt = Belt.forDays(entries.length);
    final clips = [
      for (final e in entries)
        if (e.isFilmed) e,
    ];
    final text = belt.isDark ? Palette.milk : Palette.ink;

    return Panel(
      color: belt.color,
      textColor: text,
      radius: 38,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(task.name, style: body(16, weight: FontWeight.w500)),
                    const SizedBox(height: 6),
                    Text(
                      clips.isEmpty
                          ? 'Your first clip starts it'
                          : entries.length == 1
                          ? 'Your first day'
                          : 'Your first ${entries.length} days',
                      style: heading(34),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      clips.length == 1 ? '1 clip' : '${clips.length} clips',
                      style: body(16),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Coach(
                clips.isEmpty ? Mood.thinking : Mood.happy,
                belt: belt,
                width: 130,
              ),
            ],
          ),
          if (clips.isNotEmpty) ...[
            const SizedBox(height: 14),
            Rows(
              columns: 4,
              gap: 6,
              children: [
                for (final e in _spread(clips))
                  AspectRatio(aspectRatio: 1, child: ClipThumb(e.thumb, radius: 18)),
              ],
            ),
            const SizedBox(height: 14),
            PillButton(
              'Watch',
              icon: AppIcons.film,
              height: 56,
              color: belt.isDark ? Palette.milk : Palette.ink,
              textColor: belt.isDark ? Palette.ink : Palette.milk,
              onTap: () => context.push(AppRoutes.recap(task.id)),
            ),
          ],
        ],
      ),
    );
  }

  /// Up to four clips, from the first to the newest.
  List<Entry> _spread(List<Entry> clips) => clips.length <= 4
      ? clips
      : [for (var i = 0; i < 4; i++) clips[(clips.length - 1) * i ~/ 3]];
}
