part of 'recap_bloc.dart';

class RecapState extends Equatable {
  const RecapState({
    required this.clips,
    this.index = 0,
    this.playing = true,
    this.ended = false,
  });

  final List<RecapClip> clips;
  final int index;
  final bool playing;

  /// The last clip is over.
  final bool ended;

  RecapClip? get current => clips.isEmpty ? null : clips[index];

  RecapState copyWith({int? index, bool? playing, bool? ended}) => RecapState(
    clips: clips,
    index: index ?? this.index,
    playing: playing ?? this.playing,
    ended: ended ?? this.ended,
  );

  @override
  List<Object?> get props => [clips.length, index, playing, ended];
}
