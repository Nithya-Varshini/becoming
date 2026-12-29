import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/recap_service.dart';

part 'recap_event.dart';
part 'recap_state.dart';

/// Plays all clips one after the other.
class RecapBloc extends Bloc<RecapEvent, RecapState> {
  RecapBloc(List<RecapClip> clips) : super(RecapState(clips: clips)) {
    on<RecapClipEnded>((event, emit) {
      if (event.index != state.index) return;
      if (state.index + 1 < state.clips.length) {
        emit(state.copyWith(index: state.index + 1));
      } else {
        emit(state.copyWith(playing: false, ended: true));
      }
    });
    on<RecapSkipped>((event, emit) {
      final to = state.index + (event.forward ? 1 : -1);
      if (to < 0 || to >= state.clips.length) return;
      emit(state.copyWith(index: to, playing: true, ended: false));
    });
    on<RecapPlayToggled>((event, emit) {
      emit(
        state.ended
            ? state.copyWith(index: 0, playing: true, ended: false)
            : state.copyWith(playing: !state.playing),
      );
    });
  }
}
