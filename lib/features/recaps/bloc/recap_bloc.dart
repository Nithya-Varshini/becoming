import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'recap_event.dart';
part 'recap_state.dart';

/// Goes through the clips of a recap, one after the other.
class RecapBloc extends Bloc<RecapEvent, RecapState> {
  RecapBloc({required int clips}) : super(RecapState(count: clips)) {
    on<RecapClipEnded>((event, emit) {
      if (event.index == state.index && !state.ended) _go(1, emit);
    });
    on<RecapSkipped>((event, emit) => _go(event.forward ? 1 : -1, emit));
    on<RecapHeld>((event, emit) => emit(state.copyWith(held: event.held)));
    on<RecapRestarted>(
      (event, emit) =>
          emit(RecapState(count: state.count, round: state.round + 1)),
    );
  }

  void _go(int by, Emitter<RecapState> emit) {
    if (state.ended) return;
    final to = state.index + by;
    if (to >= state.count) {
      emit(state.copyWith(ended: true, held: false));
    } else {
      // Before the first clip there is only the first clip again.
      emit(
        state.copyWith(
          index: to < 0 ? 0 : to,
          round: state.round + 1,
          held: false,
        ),
      );
    }
  }
}
