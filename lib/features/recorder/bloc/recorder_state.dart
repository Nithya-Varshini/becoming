part of 'recorder_bloc.dart';

enum RecorderStatus {
  opening,

  /// The user said no. They can be asked again.
  denied,

  /// The user said no for good. Only the phone's settings can change it.
  blocked,
  failed,
  ready,
  counting,
  filming,
  saving,
  taken,
}

class RecorderState extends Equatable {
  const RecorderState({
    this.status = RecorderStatus.opening,
    this.countdown = 0,
    this.path,
    this.fromAlbum = false,
    this.session = 0,
  });

  final RecorderStatus status;

  /// 3, 2 or 1 while counting down.
  final int countdown;

  /// The finished video, when [status] is taken.
  final String? path;
  final bool fromAlbum;

  /// Goes up each time the camera opens, so the preview is built again.
  final int session;

  bool get isBusy =>
      status == RecorderStatus.counting ||
      status == RecorderStatus.filming ||
      status == RecorderStatus.saving;

  bool get showsCamera => status == RecorderStatus.ready || isBusy;

  @override
  List<Object?> get props => [status, countdown, path, fromAlbum, session];
}
