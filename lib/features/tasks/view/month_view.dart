import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/clip_view.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../data/models/entry.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';

/// Past days as a calendar. Filmed days show their picture.
class MonthView extends StatefulWidget {
  const MonthView({
    super.key,
    required this.task,
    required this.entries,
    required this.today,
  });

  final Task task;
  final List<Entry> entries;
  final DateTime today;

  @override
  State<MonthView> createState() => _MonthViewState();
}

class _MonthViewState extends State<MonthView> {
  late DateTime _month = DateTime(widget.today.year, widget.today.month);
  late DateTime? _picked = widget.entries.lastOrNull?.day;

  void _move(int by) => setState(() {
    _month = DateTime(_month.year, _month.month + by);
    _picked = widget.entries
        .where((e) => _inMonth(e.day))
        .lastOrNull
        ?.day;
  });

  bool _inMonth(DateTime d) => d.year == _month.year && d.month == _month.month;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final start = widget.task.startDay;
    final canGoBack = _month.isAfter(DateTime(start.year, start.month));
    final canGoOn = _month.isBefore(
      DateTime(widget.today.year, widget.today.month),
    );
    final byDay = {
      for (final (i, e) in widget.entries.indexed)
        e.day: (entry: e, number: i + 1),
    };
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final offset = DateTime(_month.year, _month.month).weekday - 1;
    final picked = _picked == null ? null : byDay[_picked];
    final inMonth = widget.entries.where((e) => _inMonth(e.day)).toList();
    final filmed = inMonth.where((e) => e.isFilmed).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
          child: Column(
            children: [
              Row(
                children: [
                  RoundButton(
                    AppIcons.back,
                    size: 44,
                    label: 'Month before',
                    color: Colors.transparent,
                    iconColor: canGoBack ? c.text : c.line,
                    onTap: canGoBack ? () => _move(-1) : null,
                  ),
                  Expanded(
                    child: Text(
                      _month.year == widget.today.year
                          ? monthNames[_month.month - 1]
                          : '${monthNames[_month.month - 1]} ${_month.year}',
                      textAlign: TextAlign.center,
                      style: heading(22),
                    ),
                  ),
                  RoundButton(
                    AppIcons.next,
                    size: 44,
                    label: 'Month after',
                    color: Colors.transparent,
                    iconColor: canGoOn ? c.text : c.line,
                    onTap: canGoOn ? () => _move(1) : null,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Rows(
                columns: 7,
                gap: 6,
                children: [
                  for (final d in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                    Text(
                      d,
                      textAlign: TextAlign.center,
                      style: body(15, color: c.sub),
                    ),
                  for (var i = 0; i < offset; i++) const SizedBox(),
                  for (var d = 1; d <= days; d++)
                    _cell(context, DateTime(_month.year, _month.month, d), byDay),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (picked != null)
          _Summary(task: widget.task, entry: picked.entry, number: picked.number),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
          child: Text(
            '$filmed filmed, ${inMonth.length - filmed} done without a clip',
            style: body(15, color: c.sub),
          ),
        ),
      ],
    );
  }

  Widget _cell(
    BuildContext context,
    DateTime day,
    Map<DateTime, ({Entry entry, int number})> byDay,
  ) {
    final c = context.colors;
    final found = byDay[day];
    final isToday = day == widget.today;
    final active = !day.isBefore(widget.task.startDay) && !day.isAfter(widget.today);
    final number = Text(
      '${day.day}',
      style: body(
        15,
        weight: FontWeight.w600,
        color: found == null ? (active ? c.text : c.sub) : null,
      ),
    );

    if (found == null) {
      return Container(
        height: 46,
        alignment: Alignment.center,
        decoration: active
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isToday ? c.text : c.sub.withValues(alpha: .45),
                  width: isToday ? 2.5 : 1.5,
                ),
              )
            : null,
        child: number,
      );
    }

    final belt = Belt.forDays(found.number);
    final thumb = found.entry.thumb;
    return Pressable(
      onTap: () => setState(() => _picked = day),
      label: '${longDate(day)}, ${found.entry.isFilmed ? 'filmed' : 'done'}',
      selected: day == _picked,
      child: Container(
        height: 46,
        alignment: Alignment.center,
        foregroundDecoration: day == _picked
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: c.text, width: 3),
              )
            : null,
        decoration: BoxDecoration(
          color: belt.color,
          borderRadius: BorderRadius.circular(14),
        ),
        child: thumb == null
            ? DefaultTextStyle.merge(
                style: TextStyle(color: belt.isDark ? Palette.milk : Palette.ink),
                child: number,
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  ClipThumb(thumb, radius: 14),
                  Positioned(
                    left: 4,
                    top: 3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: Palette.milk,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        '${day.day}',
                        style: body(12, weight: FontWeight.w700, color: Palette.ink),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.task, required this.entry, required this.number});

  final Task task;
  final Entry entry;
  final int number;

  @override
  Widget build(BuildContext context) {
    final belt = Belt.forDays(number);
    return Panel(
      color: belt.color,
      textColor: belt.isDark ? Palette.milk : Palette.ink,
      padding: const EdgeInsets.all(12),
      onTap: () => context.push(AppRoutes.day(task.id, dayKey(entry.day))),
      child: Row(
        children: [
          if (entry.isFilmed) ...[
            SizedBox.square(
              dimension: 116,
              child: ClipThumb(entry.thumb, radius: 24),
            ),
            const SizedBox(width: 16),
          ] else
            const SizedBox(width: 8, height: 90),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Day $number', style: heading(30)),
                const SizedBox(height: 2),
                Text(longDate(entry.day), style: body(16)),
                if (entry.note.isNotEmpty)
                  Text(
                    '“${entry.note}”',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: body(16),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
