import 'dart:typed_data';

import '../../../core/services/media_service.dart';
import '../../../core/utils/day.dart';
import '../../../data/models/clip_filter.dart';
import '../../../data/models/entry.dart';

/// Film strip and saving, for the clip editor.
class EditorService {
  const EditorService(this._media);

  final MediaService _media;

  Future<List<Uint8List>> filmStrip(String path, Duration length) =>
      _media.filmStrip(path, length);

  Future<SavedClip> save({
    required String taskId,
    required DateTime day,
    required String path,
    required ClipKind kind,
    required Duration start,
    required Duration end,
    required Duration length,
    required ClipFilter filter,
    void Function(double)? onProgress,
  }) {
    // The time makes the name new, so an old clip is never overwritten.
    final name =
        '${taskId}_${dayKey(day)}_${DateTime.now().millisecondsSinceEpoch}';
    return kind == ClipKind.photo
        ? _media.savePhoto(sourcePath: path, name: name, filter: filter)
        : _media.saveClip(
            sourcePath: path,
            name: name,
            start: start,
            end: end,
            length: length,
            filter: filter,
            onProgress: onProgress,
          );
  }
}
