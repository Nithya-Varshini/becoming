part of 'recorder_bloc.dart';

sealed class RecorderEvent extends Equatable {
  const RecorderEvent();

  @override
  List<Object?> get props => [];
}

class RecorderOpened extends RecorderEvent {
  const RecorderOpened();
}

/// The app went to the background, so the camera must be let go.
class RecorderHidden extends RecorderEvent {
  const RecorderHidden();
}

class RecorderShown extends RecorderEvent {
  const RecorderShown();
}

class RecorderShutterPressed extends RecorderEvent {
  const RecorderShutterPressed({required this.timer, required this.kind});

  /// Seconds to count down first.
  final int timer;
  final ClipKind kind;

  @override
  List<Object?> get props => [timer, kind];
}

class RecorderCameraFlipped extends RecorderEvent {
  const RecorderCameraFlipped();
}

class RecorderAlbumOpened extends RecorderEvent {
  const RecorderAlbumOpened();
}

class RecorderSettingsOpened extends RecorderEvent {
  const RecorderSettingsOpened();
}

class _CountdownTicked extends RecorderEvent {
  const _CountdownTicked(this.left);

  final int left;

  @override
  List<Object?> get props => [left];
}

class _TimeUp extends RecorderEvent {
  const _TimeUp();
}
