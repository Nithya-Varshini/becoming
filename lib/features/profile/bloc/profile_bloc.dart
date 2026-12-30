import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/day.dart';
import '../../../data/models/profile.dart';
import '../services/profile_service.dart';

part 'profile_event.dart';
part 'profile_state.dart';

/// The user's name, look and reminders.
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(this._service) : super(ProfileState(_service.load())) {
    on<ProfileNamed>((e, emit) => _save(_now.copyWith(name: e.name.trim()), emit));
    on<ProfileOnboarded>((e, emit) => _save(_now.copyWith(onboarded: true), emit));
    on<ProfileOpened>(
      (e, emit) => _save(_now.copyWith(lastOpenDay: dayKey(e.day)), emit),
    );
    on<ProfileDarkModeChanged>(
      (e, emit) => _save(_now.copyWith(darkMode: e.on), emit),
    );
    on<ProfileCountdownChanged>(
      (e, emit) => _save(_now.copyWith(countdown: e.on), emit),
    );
    on<ProfileReminderChanged>((e, emit) {
      final reminders = [..._now.reminders];
      reminders[e.slot] = e.reminder;
      return _save(_now.copyWith(reminders: reminders), emit);
    });
    on<ProfileRemindersSwitched>(
      (e, emit) => _save(_now.copyWith(remindersOn: e.on), emit),
    );
    on<ProfileShareUsageChanged>(
      (e, emit) => _save(_now.copyWith(shareUsage: e.on), emit),
    );
  }

  final ProfileService _service;

  Profile get _now => state.profile;

  Future<void> _save(Profile profile, Emitter<ProfileState> emit) async {
    emit(ProfileState(profile));
    await _service.save(profile);
  }
}
