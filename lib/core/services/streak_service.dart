import 'package:equatable/equatable.dart';

import '../utils/day.dart';

class Streak extends Equatable {
  const Streak({
    this.count = 0,
    this.best = 0,
    this.litToday = false,
    this.missedInARow = 0,
    this.cameBack = false,
    this.beatBest = false,
  });

  final int count;
  final int best;

  /// True after any one task is done today.
  final bool litToday;

  /// Whole days missed just before today. Today itself never counts as missed.
  final int missedInARow;

  /// Done today, right after a missed day.
  final bool cameBack;

  /// Today the streak got longer than the best one from before a missed day. An
  /// unbroken streak is its own best every day, so that doesn't count.
  final bool beatBest;

  /// A shorter best is not worth a party.
  static const beatFrom = 7;

  /// From 60 days the flame has blue in it.
  static const blueFrom = 60;

  bool get isBlue => litToday && count >= blueFrom;

  bool get missedOne => !litToday && missedInARow == 1;

  bool get startedOver => !litToday && missedInARow >= 2 && best > 0;

  @override
  List<Object?> get props => [
    count,
    best,
    litToday,
    missedInARow,
    cameBack,
    beatBest,
  ];
}

/// The streak rules:
/// * a day counts when any one task is done;
/// * one missed day takes one off the number;
/// * two missed days in a row set it back to 0;
/// * today is never counted as missed while it isn't over;
/// * a day on which every task was paused changes nothing.
class StreakService {
  const StreakService();

  Streak calculate(
    Iterable<DateTime> doneDays,
    DateTime today, {
    bool Function(DateTime day)? rested,
  }) {
    final done = {
      for (final d in doneDays)
        if (!d.isAfter(today)) dayKey(d),
    };
    if (done.isEmpty) return const Streak();

    final first = parseDay(done.reduce((a, b) => a.compareTo(b) < 0 ? a : b));
    final total = daysBetween(first, today);
    var count = 0;
    var best = 0;
    var missed = 0;
    var cameBack = false;
    var beatBest = false;
    // A day was missed after the best streak so far.
    var fell = false;

    for (var i = 0; i <= total; i++) {
      final day = addDays(first, i);
      final isDone = done.contains(dayKey(day));
      if (isDone) {
        count++;
        cameBack = missed > 0;
        missed = 0;
        beatBest = fell && count > best && best >= Streak.beatFrom;
        if (count > best) {
          best = count;
          fell = false;
        }
      } else if (rested?.call(day) ?? false) {
        missed = 0;
      } else if (i < total) {
        missed++;
        fell = true;
        count = missed >= 2 ? 0 : (count > 0 ? count - 1 : 0);
      }
    }

    final litToday = done.contains(dayKey(today));
    return Streak(
      count: count,
      best: best,
      litToday: litToday,
      missedInARow: missed,
      cameBack: litToday && cameBack,
      beatBest: litToday && beatBest,
    );
  }
}
