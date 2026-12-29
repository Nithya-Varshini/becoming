part of 'editor_bloc.dart';

enum EditorStatus { loading, broken, ready, saving, saved, failed }

class EditorState extends Equatable {
  const EditorState({
    required this.day,
    this.status = EditorStatus.loading,
    this.length = Duration.zero,
    this.start = Duration.zero,
    this.end = Duration.zero,
    this.filter = ClipFilter.original,
    this.strip = const [],
    this.progress = 0,
    this.saved,
  });

  /// The day this clip will count for.
  final DateTime day;
  final EditorStatus status;
  final Duration length;
  final Duration start;
  final Duration end;
  final ClipFilter filter;

  /// Small pictures for the trim bar.
  final List<Uint8List> strip;

  /// How much of the video is saved, from 0 to 1.
  final double progress;
  final SavedClip? saved;

  bool get canEdit =>
      status == EditorStatus.ready || status == EditorStatus.failed;

  EditorState copyWith({
    DateTime? day,
    EditorStatus? status,
    Duration? length,
    Duration? start,
    Duration? end,
    ClipFilter? filter,
    List<Uint8List>? strip,
    double? progress,
    SavedClip? saved,
  }) => EditorState(
    day: day ?? this.day,
    status: status ?? this.status,
    length: length ?? this.length,
    start: start ?? this.start,
    end: end ?? this.end,
    filter: filter ?? this.filter,
    strip: strip ?? this.strip,
    progress: progress ?? this.progress,
    saved: saved ?? this.saved,
  );

  @override
  List<Object?> get props => [
    day,
    status,
    length,
    start,
    end,
    filter,
    strip.length,
    progress,
    saved,
  ];
}
