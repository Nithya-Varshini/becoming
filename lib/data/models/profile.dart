import 'package:equatable/equatable.dart';

/// A daily reminder. [minutes] is the time of day, counted from midnight.
class Reminder extends Equatable {
  const Reminder({required this.on, required this.minutes});

  factory Reminder.fromJson(Map<String, dynamic> j) =>
      Reminder(on: j['on'] as bool, minutes: j['minutes'] as int);

  final bool on;
  final int minutes;

  String get clock =>
      '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')}';

  Reminder copyWith({bool? on, int? minutes}) =>
      Reminder(on: on ?? this.on, minutes: minutes ?? this.minutes);

  Map<String, dynamic> toJson() => {'on': on, 'minutes': minutes};

  @override
  List<Object?> get props => [on, minutes];
}

class Profile extends Equatable {
  const Profile({
    this.name = '',
    this.face = 'thumbs',
    this.onboarded = false,
    this.darkMode = false,
    this.timer = 0,
    this.lastOpenDay = '',
    this.reminders = const [
      Reminder(on: true, minutes: 7 * 60 + 30),
      Reminder(on: false, minutes: 13 * 60),
      Reminder(on: true, minutes: 20 * 60 + 30),
    ],
    this.remindersOn = false,
    this.shareUsage = true,
  });

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
    name: j['name'] as String? ?? '',
    face: j['face'] as String? ?? 'thumbs',
    onboarded: j['onboarded'] as bool? ?? false,
    darkMode: j['darkMode'] as bool? ?? true,
    timer: j['timer'] as int? ?? 0,
    lastOpenDay: j['lastOpenDay'] as String? ?? '',
    reminders: [
      for (final r in j['reminders'] as List<dynamic>)
        Reminder.fromJson(r as Map<String, dynamic>),
    ],
    remindersOn: j['remindersOn'] as bool? ?? false,
    shareUsage: j['shareUsage'] as bool? ?? true,
  );

  final String name;

  /// The name of the picture the user chose for themselves.
  final String face;
  final bool onboarded;
  final bool darkMode;

  /// Seconds to count down before filming. 0 is off.
  final int timer;

  /// The last day the app was opened, to greet the user once a day.
  final String lastOpenDay;

  /// Morning, afternoon and evening.
  final List<Reminder> reminders;

  /// True once the user has turned reminders on.
  final bool remindersOn;

  /// Send crashes and simple events, never what the user wrote or filmed.
  final bool shareUsage;

  /// "7:30, 20:30", or "Off".
  String get reminderTimes {
    final on = [
      for (final r in reminders)
        if (r.on) r.clock,
    ];
    return !remindersOn || on.isEmpty ? 'Off' : on.join(', ');
  }

  Profile copyWith({
    String? name,
    String? face,
    bool? onboarded,
    bool? darkMode,
    int? timer,
    String? lastOpenDay,
    List<Reminder>? reminders,
    bool? remindersOn,
    bool? shareUsage,
  }) => Profile(
    name: name ?? this.name,
    face: face ?? this.face,
    onboarded: onboarded ?? this.onboarded,
    darkMode: darkMode ?? this.darkMode,
    timer: timer ?? this.timer,
    lastOpenDay: lastOpenDay ?? this.lastOpenDay,
    reminders: reminders ?? this.reminders,
    remindersOn: remindersOn ?? this.remindersOn,
    shareUsage: shareUsage ?? this.shareUsage,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'face': face,
    'onboarded': onboarded,
    'darkMode': darkMode,
    'timer': timer,
    'lastOpenDay': lastOpenDay,
    'reminders': [for (final r in reminders) r.toJson()],
    'remindersOn': remindersOn,
    'shareUsage': shareUsage,
  };

  @override
  List<Object?> get props => [
    name,
    face,
    onboarded,
    darkMode,
    timer,
    lastOpenDay,
    reminders,
    remindersOn,
    shareUsage,
  ];
}
