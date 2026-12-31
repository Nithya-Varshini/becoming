import 'package:camera/camera.dart';

/// Owns the camera. The bloc tells it what to do, the screen shows
/// [controller].
class RecorderService {
  List<CameraDescription> _cameras = const [];
  int _index = 0;
  CameraController? _controller;

  CameraController? get controller => _controller;

  bool get canSwitch => _cameras.length > 1;

  Future<void> open({required bool microphone}) async {
    if (_cameras.isEmpty) {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        throw CameraException('noCamera', 'This phone has no camera.');
      }
      final back = _cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
      _index = back < 0 ? 0 : back;
    }
    await close();
    final controller = CameraController(
      _cameras[_index],
      ResolutionPreset.high,
      enableAudio: microphone,
    );
    try {
      await controller.initialize();
    } catch (_) {
      await controller.dispose();
      rethrow;
    }
    _controller = controller;
  }

  Future<void> flip({required bool microphone}) async {
    final facing = _cameras[_index].lensDirection;
    final other = _cameras.indexWhere(
      (c) =>
          c.lensDirection != facing &&
          c.lensDirection != CameraLensDirection.external,
    );
    if (other < 0) return;
    _index = other;
    await open(microphone: microphone);
  }

  Future<void> start() => _controller!.startVideoRecording();

  /// Ends the recording and returns the path of the video.
  Future<String> stop() async {
    final video = await _controller!.stopVideoRecording();
    await _freeze();
    return video.path;
  }

  /// Takes a photo and returns its path.
  Future<String> takePhoto() async {
    final photo = await _controller!.takePicture();
    await _freeze();
    return photo.path;
  }

  /// Leaves the last picture on the screen.
  Future<void> _freeze() async {
    try {
      await _controller!.pausePreview();
    } on CameraException {
      // It only keeps moving.
    }
  }

  Future<void> resume() => _controller!.resumePreview();

  Future<void> close() async {
    final old = _controller;
    _controller = null;
    await old?.dispose();
  }
}
