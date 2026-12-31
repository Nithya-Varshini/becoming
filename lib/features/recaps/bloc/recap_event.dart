part of 'recap_bloc.dart';

sealed class RecapEvent extends Equatable {
  const RecapEvent();

  @override
  List<Object?> get props => [];
}

/// A clip is almost over. [index] is the clip, so that a late message from an
/// older one is ignored.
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

/// A finger on the screen stops the clip until it is lifted.
class RecapHeld extends RecapEvent {
  const RecapHeld({required this.held});

  final bool held;

  @override
  List<Object?> get props => [held];
}

class RecapRestarted extends RecapEvent {
  const RecapRestarted();
}
