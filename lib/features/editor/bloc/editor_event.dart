part of 'editor_bloc.dart';

sealed class EditorEvent extends Equatable {
  const EditorEvent();

  @override
  List<Object?> get props => [];
}

/// The player knows how long the video is.
class EditorVideoLoaded extends EditorEvent {
  const EditorVideoLoaded(this.length);

  final Duration length;

  @override
  List<Object?> get props => [length];
}

class EditorVideoFailed extends EditorEvent {
  const EditorVideoFailed();
}

/// The left end was dragged.
class EditorStartMoved extends EditorEvent {
  const EditorStartMoved(this.to);

  final Duration to;

  @override
  List<Object?> get props => [to];
}

/// The right end was dragged.
class EditorEndMoved extends EditorEvent {
  const EditorEndMoved(this.to);

  final Duration to;

  @override
  List<Object?> get props => [to];
}

/// The whole selection was dragged, so its length stays the same.
class EditorRangeMoved extends EditorEvent {
  const EditorRangeMoved(this.start);

  final Duration start;

  @override
  List<Object?> get props => [start];
}

class EditorFilterPicked extends EditorEvent {
  const EditorFilterPicked(this.filter);

  final ClipFilter filter;

  @override
  List<Object?> get props => [filter];
}

class EditorDayPicked extends EditorEvent {
  const EditorDayPicked(this.day);

  final DateTime day;

  @override
  List<Object?> get props => [day];
}

class EditorSaved extends EditorEvent {
  const EditorSaved();
}

class _EditorProgressed extends EditorEvent {
  const _EditorProgressed(this.progress);

  final double progress;

  @override
  List<Object?> get props => [progress];
}
