import 'package:permission_handler/permission_handler.dart';

enum CameraAccess { granted, denied, blocked }

/// Asks for the camera and microphone. The album needs no question on
/// Android, because the phone's own picker hands over only the chosen video.
class PermissionService {
  const PermissionService();

  Future<({CameraAccess camera, bool microphone})> askToFilm() async {
    final result = await [Permission.camera, Permission.microphone].request();
    return _read(result[Permission.camera], result[Permission.microphone]);
  }

  /// Looks at the permissions without asking the user.
  Future<({CameraAccess camera, bool microphone})> check() async =>
      _read(await Permission.camera.status, await Permission.microphone.status);

  Future<void> openSettings() async {
    await openAppSettings();
  }

  ({CameraAccess camera, bool microphone}) _read(
    PermissionStatus? camera,
    PermissionStatus? microphone,
  ) {
    final access = switch (camera) {
      PermissionStatus.granted || PermissionStatus.limited => CameraAccess.granted,
      PermissionStatus.permanentlyDenied ||
      PermissionStatus.restricted => CameraAccess.blocked,
      _ => CameraAccess.denied,
    };
    return (camera: access, microphone: microphone?.isGranted ?? false);
  }
}
