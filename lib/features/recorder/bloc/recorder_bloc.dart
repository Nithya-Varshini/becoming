import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/media_service.dart';
import '../../../core/services/permission_service.dart';
import '../../../data/models/entry.dart';
import '../services/recorder_service.dart';

part 'recorder_event.dart';
part 'recorder_state.dart';

/// Permissions, the timer, filming, taking a photo and choosing from the album.
class RecorderBloc extends Bloc<RecorderEvent, RecorderState> {
  RecorderBloc(this.camera, this._permissions, this._media)
    : super(const RecorderState()) {
    on<RecorderOpened>(_onOpened);
    on<RecorderHidden>(_onHidden);
    on<RecorderShown>(_onShown);
    on<RecorderShutterPressed>(_onShutter);
    on<RecorderCameraFlipped>(_onFlipped);
    on<RecorderAlbumOpened>(_onAlbum);
    on<RecorderSettingsOpened>((_, _) => _permissions.openSettings());
    on<_CountdownTicked>(_onTick);
    on<_TimeUp>(_onTimeUp);
  }

  /// The longest clip. The screen shows a ring, never this number.
  static const maxLength = Duration(seconds: 5);

  final RecorderService camera;
  final PermissionService _permissions;
  final MediaService _media;

  Timer? _timer;
  bool _microphone = false;
  bool _opening = false;
  bool _picking = false;
  ClipKind _kind = ClipKind.video;

  Future<void> _onOpened(
    RecorderOpened event,
    Emitter<RecorderState> emit,
  ) async {
    emit(RecorderState(session: state.session));
    final access = await _permissions.askToFilm();
    await _open(access, emit);
  }

  Future<void> _open(
    ({CameraAccess camera, bool microphone}) access,
    Emitter<RecorderState> emit,
  ) async {
    if (_opening || isClosed) return;
    _opening = true;
    try {
      _microphone = access.microphone;
      if (access.camera != CameraAccess.granted) {
        emit(
          RecorderState(
            status: access.camera == CameraAccess.blocked
                ? RecorderStatus.blocked
                : RecorderStatus.denied,
            session: state.session,
          ),
        );
        return;
      }
      await camera.open(microphone: _microphone);
      emit(
        RecorderState(status: RecorderStatus.ready, session: state.session + 1),
      );
    } catch (_) {
      emit(
        RecorderState(status: RecorderStatus.failed, session: state.session),
      );
    } finally {
      _opening = false;
    }
  }

  Future<void> _onHidden(
    RecorderHidden event,
    Emitter<RecorderState> emit,
  ) async {
    // The permission question and the album also cover the app for a moment.
    if (!state.showsCamera || _picking) return;
    // What was taken stays, and only the camera is let go.
    if (state.status == RecorderStatus.taken) {
      emit(
        RecorderState(
          status: RecorderStatus.taken,
          path: state.path,
          kind: state.kind,
          fromAlbum: state.fromAlbum,
          session: state.session + 1,
        ),
      );
      return camera.close();
    }
    _timer?.cancel();
    emit(RecorderState(session: state.session));
    await camera.close();
  }

  Future<void> _onShown(
    RecorderShown event,
    Emitter<RecorderState> emit,
  ) async {
    if (_picking || camera.controller != null) return;
    if (state.status == RecorderStatus.taken) return;
    final access = await _permissions.check();
    // Don't replace "not allowed" with itself while the question is open.
    if (access.camera != CameraAccess.granted) return;
    await _open(access, emit);
  }

  Future<void> _onShutter(
    RecorderShutterPressed event,
    Emitter<RecorderState> emit,
  ) async {
    if (state.status == RecorderStatus.counting) {
      _timer?.cancel();
      emit(RecorderState(status: RecorderStatus.ready, session: state.session));
      return;
    }
    if (state.status == RecorderStatus.filming) return _finish(emit);
    _kind = event.kind;
    if (state.status == RecorderStatus.taken) {
      if (!await _again(emit)) return;
    } else if (state.status != RecorderStatus.ready) {
      return;
    }
    if (event.timer == 0) return _start(emit);

    var left = event.timer;
    emit(_counting(left));
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      left--;
      if (left <= 0) timer.cancel();
      if (!isClosed) add(_CountdownTicked(left));
    });
  }

  /// Shows the camera again after something was taken.
  Future<bool> _again(Emitter<RecorderState> emit) async {
    try {
      if (camera.controller == null) {
        await camera.open(microphone: _microphone);
      } else {
        await camera.resume();
      }
      emit(
        RecorderState(status: RecorderStatus.ready, session: state.session + 1),
      );
      return true;
    } catch (_) {
      emit(
        RecorderState(status: RecorderStatus.failed, session: state.session),
      );
      return false;
    }
  }

  RecorderState _counting(int left) => RecorderState(
    status: RecorderStatus.counting,
    countdown: left,
    session: state.session,
  );

  Future<void> _onTick(
    _CountdownTicked event,
    Emitter<RecorderState> emit,
  ) async {
    if (state.status != RecorderStatus.counting) return;
    if (event.left > 0) {
      emit(_counting(event.left));
    } else {
      await _start(emit);
    }
  }

  Future<void> _start(Emitter<RecorderState> emit) async {
    if (_kind == ClipKind.photo) return _keep(camera.takePhoto, emit);
    try {
      await camera.start();
      emit(
        RecorderState(status: RecorderStatus.filming, session: state.session),
      );
      _timer = Timer(maxLength, () {
        if (!isClosed) add(const _TimeUp());
      });
    } catch (_) {
      emit(
        RecorderState(status: RecorderStatus.failed, session: state.session),
      );
    }
  }

  Future<void> _onTimeUp(_TimeUp event, Emitter<RecorderState> emit) async {
    if (state.status == RecorderStatus.filming) await _finish(emit);
  }

  Future<void> _finish(Emitter<RecorderState> emit) async {
    _timer?.cancel();
    await _keep(camera.stop, emit);
  }

  Future<void> _keep(
    Future<String> Function() take,
    Emitter<RecorderState> emit,
  ) async {
    emit(
      RecorderState(
        status: RecorderStatus.saving,
        kind: _kind,
        session: state.session,
      ),
    );
    try {
      final path = await take();
      emit(
        RecorderState(
          status: RecorderStatus.taken,
          path: path,
          kind: _kind,
          session: state.session,
        ),
      );
    } catch (_) {
      emit(
        RecorderState(status: RecorderStatus.failed, session: state.session),
      );
    }
  }

  Future<void> _onFlipped(
    RecorderCameraFlipped event,
    Emitter<RecorderState> emit,
  ) async {
    if (state.status != RecorderStatus.ready || !camera.canSwitch) return;
    emit(RecorderState(session: state.session));
    try {
      await camera.flip(microphone: _microphone);
      emit(
        RecorderState(status: RecorderStatus.ready, session: state.session + 1),
      );
    } catch (_) {
      emit(
        RecorderState(status: RecorderStatus.failed, session: state.session),
      );
    }
  }

  Future<void> _onAlbum(
    RecorderAlbumOpened event,
    Emitter<RecorderState> emit,
  ) async {
    if (_picking || state.isBusy) return;
    _picking = true;
    try {
      final path = await _media.pickFromAlbum();
      if (path == null) return;
      await camera.close();
      emit(
        RecorderState(
          status: RecorderStatus.taken,
          path: path,
          fromAlbum: true,
          session: state.session,
        ),
      );
    } finally {
      _picking = false;
    }
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await camera.close();
    return super.close();
  }
}
