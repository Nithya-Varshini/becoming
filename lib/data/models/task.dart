import 'package:equatable/equatable.dart';

import '../../core/utils/day.dart';

/// The pictures a task can use. Each is something the coach is doing.
const taskIcons = [
  'drink',
  'jog',
  'study',
  'cook',
  'sleep',
  'dance',
  'build',
  'eat',
];

/// Pictures that tasks saved by the first version may still have.
const _oldIcons = {
  'drop': 'drink',
  'shoe': 'jog',
  'book': 'study',
  'pencil': 'study',
  'moon': 'sleep',
  'note': 'dance',
};

String _iconFrom(String saved) =>
    _oldIcons[saved] ?? (taskIcons.contains(saved) ? saved : taskIcons.first);

/// Days on which a task asks for nothing.
class Pause extends Equatable {
  const Pause({this.from, this.until});

  factory Pause.fromJson(Map<String, dynamic> j) =>
      Pause(from: _day(j['from']), until: _day(j['until']));

  static DateTime? _day(Object? key) =>
      key == null ? null : parseDay(key as String);

  /// The first day off. Null when the first version paused the task, because
  /// that didn't save the day.
  final DateTime? from;

  /// The day the task comes back. Null when only the user can end the pause.
  final DateTime? until;

  bool covers(DateTime day) =>
      (from == null || !day.isBefore(from!)) &&
      (until == null || day.isBefore(until!));

  Map<String, dynamic> toJson() => {
    'from': from == null ? null : dayKey(from!),
    'until': until == null ? null : dayKey(until!),
  };

  @override
  List<Object?> get props => [from, until];
}

class Task extends Equatable {
  const Task({
    required this.id,
    required this.name,
    required this.icon,
    required this.pathDays,
    required this.startDay,
    this.becoming = '',
    this.endGoal = '',
    this.cue = '',
    this.goals = const {},
    this.pauses = const [],
  });

  factory Task.fromJson(Map<String, dynamic> j) => Task(
    id: j['id'] as String,
    name: j['name'] as String,
    icon: _iconFrom(j['icon'] as String),
    pathDays: j['pathDays'] as int,
    startDay: parseDay(j['startDay'] as String),
    becoming: j['becoming'] as String? ?? '',
    endGoal: j['endGoal'] as String? ?? '',
    cue: j['cue'] as String? ?? '',
    goals: (j['goals'] as Map<String, dynamic>? ?? const {}).map(
      (k, v) => MapEntry(int.parse(k), v as String),
    ),
    pauses: [
      for (final p in j['pauses'] as List<dynamic>? ?? const [])
        Pause.fromJson(p as Map<String, dynamic>),
      if (j['paused'] == true) const Pause(),
    ],
  );

  final String id;
  final String name;
  final String icon;

  /// How many days the user chose: 100, 365, 1,000 or their own number.
  final int pathDays;
  final DateTime startDay;

  /// "I'm becoming ..."
  final String becoming;
  final String endGoal;

  /// "I'll do it ..."
  final String cue;

  /// Goals along the way, by day number.
  final Map<int, String> goals;

  /// The pauses so far, the last one at the end.
  final List<Pause> pauses;

  bool isPausedOn(DateTime day) => pauses.any((p) => p.covers(day));

  /// The same, but only for days that are known for sure.
  bool restedOn(DateTime day) =>
      pauses.any((p) => p.from != null && p.covers(day));

  /// When the task comes back, if it is paused on [day] and has a date.
  DateTime? backOn(DateTime day) {
    for (final p in pauses) {
      if (p.covers(day)) return p.until;
    }
    return null;
  }

  Task pausedUntil(DateTime until, {required DateTime today}) => copyWith(
    pauses: [
      ...startedAgain(today).pauses,
      Pause(from: today, until: until),
    ],
  );

  /// Ends the pause that covers [today].
  Task startedAgain(DateTime today) => copyWith(
    pauses: [
      for (final p in pauses)
        if (!p.covers(today))
          p
        else if (p.from != null && p.from!.isBefore(today))
          Pause(from: p.from, until: today),
    ],
  );

  Task copyWith({
    String? name,
    String? icon,
    int? pathDays,
    String? becoming,
    String? endGoal,
    String? cue,
    Map<int, String>? goals,
    List<Pause>? pauses,
  }) => Task(
    id: id,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    pathDays: pathDays ?? this.pathDays,
    startDay: startDay,
    becoming: becoming ?? this.becoming,
    endGoal: endGoal ?? this.endGoal,
    cue: cue ?? this.cue,
    goals: goals ?? this.goals,
    pauses: pauses ?? this.pauses,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'icon': icon,
    'pathDays': pathDays,
    'startDay': dayKey(startDay),
    'becoming': becoming,
    'endGoal': endGoal,
    'cue': cue,
    'goals': goals.map((k, v) => MapEntry('$k', v)),
    'pauses': [for (final p in pauses) p.toJson()],
  };

  @override
  List<Object?> get props => [
    id,
    name,
    icon,
    pathDays,
    startDay,
    becoming,
    endGoal,
    cue,
    goals,
    pauses,
  ];
}
