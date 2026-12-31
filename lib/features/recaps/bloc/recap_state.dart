part of 'recap_bloc.dart';

class RecapState extends Equatable {
  const RecapState({
    required this.count,
    this.index = 0,
    this.round = 0,
    this.held = false,
    this.ended = false,
  });

  /// How many clips there are.
  final int count;
  final int index;

  /// A new number each time a clip starts, so the same one can start again.
  final int round;
  final bool held;

  /// The last clip is over.
  final bool ended;

  RecapState copyWith({int? index, int? round, bool? held, bool? ended}) =>
      RecapState(
        count: count,
        index: index ?? this.index,
        round: round ?? this.round,
        held: held ?? this.held,
        ended: ended ?? this.ended,
      );

  @override
  List<Object?> get props => [count, index, round, held, ended];
}
