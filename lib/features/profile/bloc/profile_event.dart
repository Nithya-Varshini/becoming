part of 'profile_bloc.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class ProfileNamed extends ProfileEvent {
  const ProfileNamed(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

class ProfileFacePicked extends ProfileEvent {
  const ProfileFacePicked(this.face);

  final String face;

  @override
  List<Object?> get props => [face];
}

class ProfileOnboarded extends ProfileEvent {
  const ProfileOnboarded();
}

/// The app was opened on this day, so the user has been greeted.
class ProfileOpened extends ProfileEvent {
  const ProfileOpened(this.day);

  final DateTime day;

  @override
  List<Object?> get props => [day];
}

class ProfileDarkModeChanged extends ProfileEvent {
  const ProfileDarkModeChanged({required this.on});

  final bool on;

  @override
  List<Object?> get props => [on];
}

/// The timer of the camera. 0 is off.
class ProfileTimerChanged extends ProfileEvent {
  const ProfileTimerChanged(this.seconds);

  final int seconds;

  @override
  List<Object?> get props => [seconds];
}

class ProfileRemindersSaved extends ProfileEvent {
  const ProfileRemindersSaved(this.reminders, {required this.on});

  final List<Reminder> reminders;

  /// The user wants them, and the phone allows them.
  final bool on;

  @override
  List<Object?> get props => [reminders, on];
}

class ProfileShareUsageChanged extends ProfileEvent {
  const ProfileShareUsageChanged({required this.on});

  final bool on;

  @override
  List<Object?> get props => [on];
}
