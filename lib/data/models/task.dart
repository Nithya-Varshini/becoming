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
    this.paused = false,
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
    paused: j['paused'] as bool? ?? false,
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
  final bool paused;

  Task copyWith({
    String? name,
    String? icon,
    int? pathDays,
    String? becoming,
    String? endGoal,
    String? cue,
    Map<int, String>? goals,
    bool? paused,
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
    paused: paused ?? this.paused,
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
    'paused': paused,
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
    paused,
  ];
}
