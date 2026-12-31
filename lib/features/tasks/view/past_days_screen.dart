import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/clip_view.dart';
import '../../../core/widgets/coach_avatar.dart';
import '../../../core/widgets/month_card.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/screen.dart';
import '../../../core/widgets/task_row.dart';
import '../../../data/models/entry.dart';
import '../../../data/models/task.dart';
import '../../../router/app_router.dart';
import '../bloc/tasks_bloc.dart';

typedef _Done = ({Entry entry, int number});

/// The past days of a task as a calendar. Filmed days show their picture.
class PastDaysScreen extends StatefulWidget {
  const PastDaysScreen({super.key, required this.taskId});

  final String taskId;

  @override
  State<PastDaysScreen> createState() => _PastDaysScreenState();
}

class _PastDaysScreenState extends State<PastDaysScreen> {
  late final TasksState _tasks = context.read<TasksBloc>().state;
  late DateTime _month = DateTime(_tasks.today.year, _tasks.today.month);
  late DateTime? _picked = _tasks.entriesOf(widget.taskId).lastOrNull?.day;

  bool _inMonth(DateTime d) => d.year == _month.year && d.month == _month.month;

  void _move(int by, List<Entry> entries) => setState(() {
    _month = DateTime(_month.year, _month.month + by);
    _picked = entries.where((e) => _inMonth(e.day)).lastOrNull?.day;
  });

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TasksBloc>().state;
    final task = tasks.task(widget.taskId);
    void leave() => context.canPop() ? context.pop() : context.go(AppRoutes.me);
    final top = TopBar('Past days', onBack: leave);
    if (task == null) return AppPage(top: top, children: const []);

    final today = tasks.today;
    final entries = tasks.entriesOf(task.id);
    final byDay = <DateTime, _Done>{
      for (final (i, e) in entries.indexed) e.day: (entry: e, number: i + 1),
    };
    final picked = byDay[_picked];
    final start = task.startDay;
    void open() =>
        context.push(AppRoutes.day(task.id, dayKey(picked!.entry.day)));

    return AppPage(
      top: top,
      buttons: [
        if (picked != null)
          PillButton('See day ${withComma(picked.number)}', onTap: open),
      ],
      children: [
        MonthCard(
          month: _month,
          title: monthTitle(_month, today),
          titleStyle: AppText.section,
          gap: Space.tiny,
          onBefore: _month.isAfter(DateTime(start.year, start.month))
              ? () => _move(-1, entries)
              : null,
          onAfter: _month.isBefore(DateTime(today.year, today.month))
              ? () => _move(1, entries)
              : null,
          cell: (day) => _cell(task, today, day, byDay[day]),
          below: _Sum(task: task, today: today, month: _month, done: byDay),
        ),
        if (picked != null) _PickedDay(picked, onTap: open),
        const Spacer(),
        const Center(
          child: CoachAvatar(Pose.mCheer, belt: Belt.yellow, width: 128),
        ),
      ],
    );
  }

  Widget _cell(Task task, DateTime today, DateTime day, _Done? done) {
    final c = context.colors;
    final radius = BorderRadius.circular(Space.medium);
    final number = AppText.detail.copyWith(fontWeight: FontWeight.w600);

    if (done == null) {
      final isToday = day == today;
      final missed = _isMissed(task, today, day);
      return Container(
        alignment: Alignment.center,
        decoration: isToday || missed
            ? BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: isToday ? c.text : c.ring, width: 2),
              )
            : null,
        child: Text(
          '${day.day}',
          textScaler: MediaQuery.textScalerOf(context)
              .clamp(maxScaleFactor: 1.3),
          style: number.copyWith(color: isToday ? c.text : c.sub),
        ),
      );
    }

    final belt = Belt.forDays(done.number);
    final filmed = done.entry.isFilmed;
    final on = day == _picked;
    return Pressable(
      onTap: () => setState(() => _picked = day),
      label: '${longDate(day)}, ${filmed ? 'filmed' : 'done'}',
      selected: on,
      child: Container(
        alignment: Alignment.center,
        foregroundDecoration: BoxDecoration(
          borderRadius: radius,
          border: on
              ? Border.all(color: c.text, width: 3)
              : belt == Belt.white || belt == Belt.black
              ? Border.all(color: c.line, width: 1.5)
              : null,
        ),
        decoration: BoxDecoration(color: belt.color, borderRadius: radius),
        child: filmed
            ? _Filmed(done.entry, radius: radius, style: number)
            : Text(
                '${day.day}',
                style: number.copyWith(
                  color: belt.isDark ? Palette.milk : Palette.ink,
                ),
              ),
      ),
    );
  }
}

/// Between the first day and yesterday, not done and not paused.
bool _isMissed(Task task, DateTime today, DateTime day) =>
    !day.isBefore(task.startDay) &&
    day.isBefore(today) &&
    !task.isPausedOn(day);

class _Filmed extends StatelessWidget {
  const _Filmed(this.entry, {required this.radius, required this.style});

  final Entry entry;
  final BorderRadius radius;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      ClipThumb(entry.thumb, radius: radius.topLeft.x),
      Positioned(
        left: Space.tiny,
        top: Space.tiny,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: Space.tiny),
          decoration: BoxDecoration(
            color: Palette.milk,
            borderRadius: BorderRadius.circular(Space.small),
          ),
          child: Text(
            '${entry.day.day}',
            style: AppText.label.copyWith(
              color: Palette.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ],
  );
}

/// "11 filmed", "16 done, not filmed" and "1 missed".
class _Sum extends StatelessWidget {
  const _Sum({
    required this.task,
    required this.today,
    required this.month,
    required this.done,
  });

  final Task task;
  final DateTime today;
  final DateTime month;
  final Map<DateTime, _Done> done;

  @override
  Widget build(BuildContext context) {
    var filmed = 0, plain = 0, missed = 0;
    for (
      var day = DateTime(month.year, month.month);
      day.month == month.month;
      day = addDays(day, 1)
    ) {
      final entry = done[day]?.entry;
      if (entry != null) {
        entry.isFilmed ? filmed++ : plain++;
      } else if (_isMissed(task, today, day)) {
        missed++;
      }
    }
    return Padding(
      padding: const EdgeInsets.only(top: Space.small, bottom: Space.tiny),
      child: DefaultTextStyle.merge(
        style: AppText.label.copyWith(
          color: context.colors.sub,
          fontWeight: FontWeight.w400,
        ),
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: Space.small,
            runSpacing: Space.tiny,
            children: [
              Text('$filmed filmed'),
              Text('$plain done, not filmed'),
              Text('$missed missed'),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickedDay extends StatelessWidget {
  const _PickedDay(this.done, {required this.onTap});

  final _Done done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.symmetric(
      horizontal: Space.large,
      vertical: Space.medium,
    ),
    onTap: onTap,
    child: Row(
      spacing: Space.medium,
      children: [
        DayPicture(done.entry, number: done.number),
        Expanded(
          child: NameAndDetail(
            'Day ${withComma(done.number)}',
            '${done.entry.day.day} ${monthNames[done.entry.day.month - 1]}',
          ),
        ),
        AppIcon(AppIcons.next, color: context.colors.sub),
      ],
    ),
  );
}

/// The small picture of a day. The colour of the belt when it wasn't filmed.
class DayPicture extends StatelessWidget {
  const DayPicture(this.entry, {super.key, required this.number});

  final Entry entry;
  final int number;

  @override
  Widget build(BuildContext context) {
    final belt = Belt.forDays(number);
    return SizedBox.square(
      dimension: Sizes.row,
      child: entry.isFilmed
          ? ClipThumb(entry.thumb, radius: Corners.inner.topLeft.x)
          : DecoratedBox(
              decoration: BoxDecoration(
                color: belt.color,
                borderRadius: Corners.inner,
              ),
              child: Center(
                child: AppIcon(
                  AppIcons.check,
                  color: belt.isDark ? Palette.milk : Palette.ink,
                ),
              ),
            ),
    );
  }
}
