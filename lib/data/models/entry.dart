import 'package:equatable/equatable.dart';

import '../../core/utils/day.dart';

/// What was made with the camera. Clips saved before there were photos are
/// videos.
enum ClipKind { video, photo }

/// One finished day of one task, with an optional clip and note.
class Entry extends Equatable {
  const Entry({
    required this.taskId,
    required this.day,
    this.clip,
    this.thumb,
    this.kind = ClipKind.video,
    this.note = '',
  });

  factory Entry.fromJson(Map<String, dynamic> j) => Entry(
    taskId: j['taskId'] as String,
    day: parseDay(j['day'] as String),
    clip: j['clip'] as String?,
    thumb: j['thumb'] as String?,
    kind: j['kind'] == ClipKind.photo.name ? ClipKind.photo : ClipKind.video,
    note: j['note'] as String? ?? '',
  );

  final String taskId;
  final DateTime day;

  /// File names inside the app's clips folder, not full paths.
  final String? clip;
  final String? thumb;
  final ClipKind kind;
  final String note;

  /// There is a video or a photo of this day.
  bool get isFilmed => clip != null;

  bool get isPhoto => isFilmed && kind == ClipKind.photo;

  String get key => keyFor(taskId, day);

  static String keyFor(String taskId, DateTime day) => '$taskId|${dayKey(day)}';

  Map<String, dynamic> toJson() => {
    'taskId': taskId,
    'day': dayKey(day),
    'clip': clip,
    'thumb': thumb,
    'kind': kind.name,
    'note': note,
  };

  @override
  List<Object?> get props => [taskId, day, clip, thumb, kind, note];
}
