import 'dart:ui';

import '../../../core/avatar/avatar_spec.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/day.dart';
import '../../../core/widgets/flame.dart';
import '../bloc/tasks_bloc.dart';

/// What the coach on the home screen widget is doing. He always encourages,
/// also after a missed day.
enum WidgetMood {
  // Nothing done yet.
  morning.picture(
    'morning',
    1.19,
    Color(0xFFB3DDDC),
    Color(0xFF96C9CD),
    middle: 0.55,
    part: 0.89,
  ),
  power.picture('power', 1.34, Color(0xFFFBD762), Color(0xFFF4C14C)),
  cheer.picture(
    'megaphone',
    1.54,
    Color(0xFFFCC5A6),
    Color(0xFFF2A47D),
    middle: 0.54,
    part: 0.91,
  ),
  late.picture(
    'night_owl',
    1.43,
    Color(0xFF2D2F60),
    Color(0xFF413E75),
    middle: 0.55,
    part: 0.89,
    light: true,
  ),
  firstDay(Pose.mCheer, 0.15, Color(0xFFF7E3A6), Color(0xFFEFD27C)),
  save.picture('firefighter', 1.18, Color(0xFFA6E3C4), Color(0xFF7FC9A6)),
  startSmall.picture(
    'plant',
    1.15,
    Color(0xFFC2DAA6),
    Color(0xFFA2C281),
    sink: -0.03,
  ),
  onBreak(Pose.mHide, -0.08, Color(0xFFB5CB9A), Color(0xFF9DB77F)),

  // Something is done.
  nice(Pose.happy, 0.17, Color(0xFF26796F), Color(0xFF1C625A), light: true),
  halfway.picture(
    'high_five',
    1.48,
    Color(0xFF2B5C96),
    Color(0xFF3A7CB7),
    light: true,
  ),
  oneLeft.picture('climber', 1.25, Color(0xFFF5A372), Color(0xFFF5AD66)),
  allDone.picture('hero', 1.30, Color(0xFFF89D8A), Color(0xFFEB8070)),
  rest(
    Pose.sleep,
    -0.08,
    Palette.nightSky,
    Color(0xFF22565E),
    light: true,
    night: true,
  ),
  back(Pose.love, 0.17, Color(0xFFF2A9A0), Color(0xFFE88F86)),

  // Big moments.
  week.picture(
    'week',
    1.18,
    Color(0xFFD2B7EA),
    Color(0xFFB99ADD),
    middle: 0.50,
    part: 0.82,
    sink: -0.03,
  ),
  best.picture('best', 1.14, Color(0xFFF1C155), Color(0xFFE7A944)),
  onFire(Pose.excited, 0.18, Color(0xFF3B3A8C), Color(0xFF2C2B70), light: true),
  trophy.picture(
    'trophy',
    1.09,
    Color(0xFF3EA2A7),
    Color(0xFF4EAEAD),
    middle: 0.50,
    part: 0.69,
  );

  /// One of the app's avatars, in the user's highest belt.
  const WidgetMood(
    Pose this.pose,
    this.sink,
    this.ground,
    this.hill, {
    this.light = false,
    this.night = false,
  }) : _file = null,
       ratio = 0,
       middle = .5,
       part = 1;

  /// A picture from assets/widget, without a background.
  const WidgetMood.picture(
    String this._file,
    this.ratio,
    this.ground,
    this.hill, {
    this.middle = .5,
    this.part = 1,
    this.sink = 0,
    this.light = false,
  }) : pose = null,
       night = false;

  final Pose? pose;

  /// The width of the picture divided by its height.
  final double ratio;

  /// Where the coach is in the picture, and how much of its width he takes.
  /// Only the sparks and confetti around him may be cut off.
  final double middle;
  final double part;

  /// How much of the height is below the bottom edge.
  final double sink;
  final Color ground;
  final Color hill;

  /// Light words, on a dark colour.
  final bool light;

  /// With a moon and stars.
  final bool night;
  final String? _file;

  String? get asset => _file == null ? null : 'assets/widget/$_file.webp';

  Color get text => light ? const Color(0xFFFFFFFF) : Palette.ink;
}

/// The mood and its words in the morning, the afternoon, the evening and late.
List<(WidgetMood, String)> widgetMoods(TasksState tasks) {
  List<(WidgetMood, String)> all(WidgetMood mood, String word) =>
      List.filled(4, (mood, word));
  final streak = tasks.streak;
  final count = streak.count;

  if (!streak.litToday) {
    if (tasks.tasks.isNotEmpty && tasks.active.isEmpty) {
      return all(WidgetMood.onBreak, 'On a break');
    }
    if (streak.best == 0) return all(WidgetMood.firstDay, 'Day 1 is today!');
    if (count == 0) return all(WidgetMood.startSmall, 'Start small today');
    if (streak.missedOne) return all(WidgetMood.save, 'Save your streak!');
    return const [
      (WidgetMood.morning, 'Rise and shine!'),
      (WidgetMood.power, 'Power up!'),
      (WidgetMood.cheer, 'Time for one task!'),
      (WidgetMood.late, 'Still time today!'),
    ];
  }

  if (_trophy(count) case final word?) return all(WidgetMood.trophy, word);
  if (count == 7) return all(WidgetMood.week, 'One full week!');
  if (streak.beatBest) return all(WidgetMood.best, 'Your best yet!');
  if (streak.cameBack) return all(WidgetMood.back, 'You are back!');
  if (tasks.allDone) {
    const day = (WidgetMood.allDone, 'All done today!');
    const evening = (WidgetMood.rest, 'Rest well!');
    return const [day, day, evening, evening];
  }
  if (streak.isBlue) return all(WidgetMood.onFire, 'On fire!');
  final left = tasks.active.length - tasks.doneToday;
  if (left == 1) return all(WidgetMood.oneLeft, 'Just 1 to go!');
  if (left > 0 && tasks.doneToday >= left) {
    return all(WidgetMood.halfway, 'Halfway there!');
  }
  return all(WidgetMood.nice, left > 0 ? 'Nice! $left to go' : 'Nice!');
}

/// The words for a streak that earns the trophy: every hundred days, and the
/// years.
String? _trophy(int count) => switch (count) {
  365 => '1 year. Amazing!',
  548 => '1.5 years strong!',
  730 => '2 years. Wow!',
  1000 => 'You are a legend!',
  > 0 when count % 100 == 0 => '${withComma(count)} days. Wow!',
  _ => null,
};

/// What the widget shows on the coming days if the app stays closed. Android
/// takes the last day that isn't after today.
Map<String, dynamic> widgetPlan(TasksState now) {
  final days = {
    // After two missed days nothing changes.
    for (var i = 0; i <= 3; i++) addDays(now.today, i),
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
          'pose': ?m.pose?.id,
          'picture': ?m.asset,
          'middle': m.middle,
          'part': m.part,
          'sink': m.sink,
          'ground': _hex(m.ground),
          'hill': _hex(m.hill),
          'text': _hex(m.text),
          'night': m.night,
        },
    },
    'days': [for (final day in days) _day(TasksBloc.onDay(now, day))],
  };
}

Map<String, dynamic> _day(TasksState tasks) {
  final streak = tasks.streak;
  final moods = widgetMoods(tasks);
  final flame = FlameLook.of(streak);
  return {
    'day': dayKey(tasks.today),
    'count': withComma(streak.count),
    'unit': streak.count == 1 ? 'day in a row' : 'days in a row',
    'moods': [for (final (mood, _) in moods) mood.name],
    'words': [for (final (_, word) in moods) word],
    'flame': _hex(flame.outer),
    'core': _hex(flame.core),
  };
}

String _hex(Color c) => '#${c.toARGB32().toRadixString(16).padLeft(8, '0')}';
