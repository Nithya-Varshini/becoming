import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pro_video_editor/pro_video_editor.dart' as pve;

import '../../data/models/clip_filter.dart';

class SavedClip {
  const SavedClip({required this.clip, required this.thumb});

  final String clip;
  final String? thumb;
}

/// Clips on the phone: where they live, and trimming, filters, pictures,
/// the album and deleting.
class MediaService {
  MediaService._(this._clips, this._temp);

  static Future<MediaService> open() async {
    final docs = await getApplicationDocumentsDirectory();
    final clips = Directory('${docs.path}/clips');
    await clips.create(recursive: true);
    return MediaService._(clips, await getTemporaryDirectory());
  }

  final Directory _clips;
  final Directory _temp;
  final ImagePicker _picker = ImagePicker();

  File file(String name) => File('${_clips.path}/$name');

  /// Opens the phone's own album picker. Returns null if nothing was chosen.
  Future<String?> pickFromAlbum() async =>
      (await _picker.pickVideo(source: ImageSource.gallery))?.path;

  /// Small pictures spread over the video, for the trim bar.
  Future<List<Uint8List>> filmStrip(
    String path,
    Duration length, {
    int count = 8,
  }) async {
    final step = length.inMilliseconds / count;
    return pve.ProVideoEditor.instance.getThumbnails(
      pve.ThumbnailConfigs(
        video: pve.EditorVideo.file(File(path)),
        outputFormat: pve.ThumbnailFormat.jpeg,
        timestamps: [
          for (var i = 0; i < count; i++)
            Duration(milliseconds: (step * (i + .5)).round()),
        ],
        outputSize: const ui.Size(120, 160),
        boxFit: pve.ThumbnailBoxFit.cover,
      ),
    );
  }

  /// Cuts the video, adds the filter and keeps the result in the app.
  /// The original file in the album is never changed.
  Future<SavedClip> saveClip({
    required String sourcePath,
    required String name,
    required Duration start,
    required Duration end,
    required Duration length,
    required ClipFilter filter,
    void Function(double progress)? onProgress,
  }) async {
    final clipName = '$name.mp4';
    final target = file(clipName);
    final matrix = filter.matrix;
    final isWhole = start == Duration.zero && end >= length;

    if (isWhole && matrix == null) {
      await File(sourcePath).copy(target.path);
    } else {
      final output = '${_temp.path}/$name-render.mp4';
      final progress = pve.ProVideoEditor.instance
          .progressStreamById(name)
          .listen((p) => onProgress?.call(p.progress));
      try {
        await pve.ProVideoEditor.instance.renderVideoToFile(
          output,
          pve.VideoRenderData(
            id: name,
            videoSegments: [
              pve.VideoSegment(
                video: pve.EditorVideo.file(File(sourcePath)),
                startTime: start,
                endTime: end,
              ),
            ],
            outputFormat: pve.VideoOutputFormat.mp4,
            enableAudio: true,
            colorFilters: [if (matrix != null) pve.ColorFilter(matrix: matrix)],
          ),
        );
      } finally {
        await progress.cancel();
      }
      await File(output).copy(target.path);
      await _deleteQuietly(File(output));
    }

    return SavedClip(clip: clipName, thumb: await _makeThumb(target, name));
  }

  /// Keeps a photo in the app, with the filter on it.
  Future<SavedClip> savePhoto({
    required String sourcePath,
    required String name,
    required ClipFilter filter,
  }) async {
    final bytes = await File(sourcePath).readAsBytes();
    final matrix = filter.matrix;
    final photoName = matrix == null ? '$name.jpg' : '$name.png';
    await file(photoName).writeAsBytes(
      matrix == null ? bytes : await _draw(bytes, matrix: matrix, width: 1080),
      flush: true,
    );
    final thumbName = '${name}_small.png';
    await file(thumbName)
        .writeAsBytes(await _draw(bytes, matrix: matrix, width: 480));
    return SavedClip(clip: photoName, thumb: thumbName);
  }

  /// The picture again as PNG, smaller and with the filter.
  Future<Uint8List> _draw(
    Uint8List bytes, {
    List<double>? matrix,
    required int width,
  }) async {
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: width,
      allowUpscaling: false,
    );
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    final recorder = ui.PictureRecorder();
    final paint = ui.Paint();
    if (matrix != null) paint.colorFilter = ui.ColorFilter.matrix(matrix);
    ui.Canvas(recorder).drawImage(image, ui.Offset.zero, paint);
    final picture = recorder.endRecording();
    final drawn = await picture.toImage(image.width, image.height);
    final data = await drawn.toByteData(format: ui.ImageByteFormat.png);
    picture.dispose();
    image.dispose();
    drawn.dispose();
    return data!.buffer.asUint8List();
  }

  Future<String?> _makeThumb(File clip, String name) async {
    try {
      final pictures = await pve.ProVideoEditor.instance.getThumbnails(
        pve.ThumbnailConfigs(
          video: pve.EditorVideo.file(clip),
          outputFormat: pve.ThumbnailFormat.jpeg,
          timestamps: const [Duration(milliseconds: 400)],
          outputSize: const ui.Size(540, 720),
          boxFit: pve.ThumbnailBoxFit.cover,
        ),
      );
      if (pictures.isEmpty) return null;
      final thumbName = '$name.jpg';
      await file(thumbName).writeAsBytes(pictures.first);
      return thumbName;
    } catch (_) {
      // The clip is safe. It only shows without a picture.
      return null;
    }
  }

  /// Puts a copy of the clip or photo in the phone's album. Returns false if
  /// the user didn't allow it.
  Future<bool> copyToAlbum(String name, {required bool isPhoto}) async {
    if (!await Gal.hasPermission() && !await Gal.requestPermission()) {
      return false;
    }
    final path = file(name).path;
    await (isPhoto ? Gal.putImage(path) : Gal.putVideo(path));
    return true;
  }

  Future<void> delete(String? name) async {
    if (name != null) await _deleteQuietly(file(name));
  }

  Future<void> _deleteQuietly(File f) async {
    try {
      if (await f.exists()) await f.delete();
    } on FileSystemException {
      // Nothing to do: the file is already gone or still in use.
    }
  }
}
