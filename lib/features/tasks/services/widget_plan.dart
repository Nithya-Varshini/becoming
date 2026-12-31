import 'dart:ui';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/belts.dart';
import '../../../core/services/streak_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/day.dart';
import '../bloc/tasks_bloc.dart';

/// How the coach on the home screen widget feels.
enum WidgetMood {
  ready(Pose.mHello, 'Ready?', Color(0xFFFFFFFF), 78, 94),
  whenToday(Pose.think, 'When today?', Color(0xFFFFFFFF), 80, 104),
  hurry(Pose.angry, 'Hurry!', Color(0xFFF0934A), 102, 122),
  nice(Pose.happy, 'Nice!', Color(0xFFF7CD52), 106, 122),
  rest(Pose.sleep, 'Rest now', Palette.night, 110, 126),
  onFire(Pose.excited, 'On fire!', Color(0xFF0E1F22), 84, 104),
  allGood(Pose.love, 'All good!', Color(0xFF62B0B8), 84, 104),
  startAgain(Pose.sad, 'Start again?', Color(0xFFECE5D6), 84, 104);

  const WidgetMood(this.pose, this.word, this.ground, this.small, this.wide);

  final Pose pose;
  final String word;
  final Color ground;

  /// The width of the coach on the small and on the wide widget.
  final double small;
  final double wide;

  bool get isDark => this == rest || this == onFire;

  Color get text => isDark ? Palette.milk : Palette.ink;

  /// A done day, and one that wasn't.
  Color get dot => isDark || ground == const Color(0xFFFFFFFF)
      ? Belt.yellow.color
      : Palette.ink;
  Color get ring => isDark ? AppColors.dark.ring : AppColors.light.ring;

  /// The mood in the morning, the afternoon and the evening.
  static List<WidgetMood> of(TasksState tasks) {
    final streak = tasks.streak;
    if (tasks.allDone) return const [rest, rest, rest];
    if (streak.isBlue) return const [onFire, onFire, onFire];
    if (streak.litToday) return const [nice, nice, nice];
    if (tasks.active.isEmpty) return const [ready, ready, ready];
    if (streak.startedOver) return const [startAgain, startAgain, startAgain];
    if (streak.missedOne) return const [allGood, allGood, allGood];
    return const [ready, whenToday, hurry];
  }

  /// The outside and the inside of the flame.
  (Color, Color) flame(Streak streak) {
    if (!streak.litToday) return (Palette.greyFlame, Palette.greyFlameCore);
    if (this == nice) return (Palette.ink, const Color(0xFFFFFFFF));
    return (
      Belt.yellow.color,
      streak.isBlue ? Palette.blue : Palette.flameCore,
    );
  }
}

/// What the widget shows on the coming days if the app stays closed. Android
/// takes the last day that isn't after today.
Map<String, dynamic> widgetPlan(TasksState now) {
  final days = {
    // After two missed days nothing changes, and after seven the last circle
    // is empty too.
    for (var i = 0; i <= 8; i++) addDays(now.today, i),
    // A task that comes back can be missed again.
    for (final t in now.tasks)
      if (t.backOn(now.today) case final back?)
        for (var i = 0; i <= 2; i++) addDays(back, i),
  }.toList()..sort();
  return {
    'belt': now.topBelt.name,
    'looks': {
      for (final m in WidgetMood.values)
        m.name: {
          'pose': m.pose.id,
          'word': m.word,
          'ground': _hex(m.ground),
          'text': _hex(m.text),
          'dot': _hex(m.dot),
          'ring': _hex(m.ring),
          'small': m.small,
          'wide': m.wide,
        },
    },
    'days': [for (final day in days) _day(TasksBloc.onDay(now, day))],
  };
}

Map<String, dynamic> _day(TasksState tasks) {
  final streak = tasks.streak;
  final moods = WidgetMood.of(tasks);
  final (flame, core) = moods.first.flame(streak);
  final done = {for (final e in tasks.entries) e.day};
  final left = tasks.active.length - tasks.doneToday;
  return {
    'day': dayKey(tasks.today),
    'count': streak.count,
    'unit': streak.count == 1 ? 'day in a row' : 'days in a row',
    'moods': [for (final m in moods) m.name],
    'flame': _hex(flame),
    'core': _hex(core),
    'title': tasks.active.isEmpty
        ? 'No tasks today'
        : left == 0
        ? 'All done for today'
        : '$left ${left == 1 ? 'task' : 'tasks'} left',
    'line': tasks.active.isEmpty
        ? ''
        : left == 0
        ? 'See you tomorrow'
        : 'Next: ${tasks.nextUp!.name}',
    'done': [
      for (var ago = 6; ago >= 0; ago--)
        done.contains(addDays(tasks.today, -ago)),
    ],
  };
}

String _hex(Color c) => '#${c.toARGB32().toRadixString(16).padLeft(8, '0')}';
