part of 'recap_bloc.dart';

sealed class RecapEvent extends Equatable {
  const RecapEvent();

  @override
  List<Object?> get props => [];
}

/// A clip came to its end. [index] is the clip, so that a late message from
/// an older one is ignored.
class RecapClipEnded extends RecapEvent {
  const RecapClipEnded(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}

class RecapSkipped extends RecapEvent {
  const RecapSkipped({required this.forward});

  final bool forward;

  @override
  List<Object?> get props => [forward];
}

class RecapPlayToggled extends RecapEvent {
  const RecapPlayToggled();
}
