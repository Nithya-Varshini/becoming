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

class ProfileCountdownChanged extends ProfileEvent {
  const ProfileCountdownChanged({required this.on});

  final bool on;

  @override
  List<Object?> get props => [on];
}

class ProfileReminderChanged extends ProfileEvent {
  const ProfileReminderChanged(this.slot, this.reminder);

  final int slot;
  final Reminder reminder;

  @override
  List<Object?> get props => [slot, reminder];
}

class ProfileRemindersSwitched extends ProfileEvent {
  const ProfileRemindersSwitched({required this.on});

  final bool on;

  @override
  List<Object?> get props => [on];
}

class ProfileShareUsageChanged extends ProfileEvent {
  const ProfileShareUsageChanged({required this.on});

  final bool on;

  @override
  List<Object?> get props => [on];
}
